import 'package:flutter/material.dart';
import '../../data/models/period_models.dart';
import '../constants/app_colors.dart';
import '../utils/date_utils.dart';
import '../utils/period_helper.dart';
import 'period_banner.dart';

class PeriodCalendar extends StatelessWidget {
  const PeriodCalendar({
    super.key,
    required this.month,
    required this.cycles,
    required this.settings,
    this.predictedNext,
  });

  final DateTime month;
  final List<PeriodCycle> cycles;
  final PeriodSettings settings;
  final DateTime? predictedNext;

  @override
  Widget build(BuildContext context) {
    final first = AppDateUtils.startOfMonth(month);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final startWeekday = first.weekday;
    final todayKey = AppDateUtils.dateKey(DateTime.now());
    final predictedKey = predictedNext != null
        ? AppDateUtils.dateKey(predictedNext!)
        : null;

    final cells = <Widget>[];
    for (var i = 1; i < startWeekday; i++) {
      cells.add(const SizedBox());
    }

    for (var day = 1; day <= daysInMonth; day++) {
      final date = DateTime(month.year, month.month, day);
      final key = AppDateUtils.dateKey(date);
      final onPeriod = PeriodHelper.isOnPeriod(date, cycles, settings);
      final isToday = key == todayKey;
      final isPredicted = key == predictedKey;

      cells.add(_DayCell(
        day: day,
        onPeriod: onPeriod,
        isToday: isToday,
        isPredicted: isPredicted,
      ));
    }

    return Column(
      children: [
        Row(
          children: ['M', 'T', 'W', 'T', 'F', 'S', 'S']
              .map(
                (d) => Expanded(
                  child: Center(
                    child: Text(
                      d,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 8),
        GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 6,
          crossAxisSpacing: 6,
          children: cells,
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _LegendDot(color: PeriodBanner.periodColor, label: 'Period'),
            const SizedBox(width: 16),
            _LegendDot(
              color: AppColors.gold.withValues(alpha: 0.5),
              label: 'Predicted',
            ),
          ],
        ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.onPeriod,
    required this.isToday,
    required this.isPredicted,
  });

  final int day;
  final bool onPeriod;
  final bool isToday;
  final bool isPredicted;

  @override
  Widget build(BuildContext context) {
    Color bg = Colors.transparent;
    Color border = AppColors.textSecondary.withValues(alpha: 0.15);
    Color textColor = Theme.of(context).textTheme.bodyLarge?.color ?? Colors.white;

    if (onPeriod) {
      bg = PeriodBanner.periodColor.withValues(alpha: 0.35);
      border = PeriodBanner.periodColor;
    } else if (isPredicted) {
      bg = AppColors.gold.withValues(alpha: 0.12);
      border = AppColors.gold.withValues(alpha: 0.5);
    }

    if (isToday) border = AppColors.gold;

    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: border, width: isToday ? 2 : 1),
      ),
      child: Center(
        child: Text(
          '$day',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: onPeriod ? Colors.white : textColor,
          ),
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 11)),
      ],
    );
  }
}
