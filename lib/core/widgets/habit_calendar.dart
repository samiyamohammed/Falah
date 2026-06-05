import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../data/models/bad_habit.dart';
import '../constants/app_colors.dart';
import '../utils/date_utils.dart';

typedef HabitDayTap = void Function(DateTime date, HabitDayLog? existing);

class HabitCalendar extends StatelessWidget {
  const HabitCalendar({
    super.key,
    required this.month,
    required this.dayLogs,
    required this.onDayTap,
  });

  final DateTime month;
  final Map<String, HabitDayLog> dayLogs;
  final HabitDayTap onDayTap;

  @override
  Widget build(BuildContext context) {
    final first = AppDateUtils.startOfMonth(month);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final startWeekday = first.weekday;
    final todayKey = AppDateUtils.dateKey(DateTime.now());
    final today = AppDateUtils.startOfDay(DateTime.now());

    final cells = <Widget>[];

    for (var i = 1; i < startWeekday; i++) {
      cells.add(const SizedBox());
    }

    for (var day = 1; day <= daysInMonth; day++) {
      final date = DateTime(month.year, month.month, day);
      final key = AppDateUtils.dateKey(date);
      final log = dayLogs[key];
      final isToday = key == todayKey;
      final isFuture = date.isAfter(today);

      cells.add(_DayCell(
        day: day,
        log: log,
        isToday: isToday,
        isFuture: isFuture,
        onTap: isFuture ? null : () => onDayTap(date, log),
      ));
    }

    return Column(
      children: [
        Row(
          children: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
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
        const SizedBox(height: 8),
        Text(
          DateFormat.yMMMM().format(month),
          style: TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.log,
    required this.isToday,
    required this.isFuture,
    this.onTap,
  });

  final int day;
  final HabitDayLog? log;
  final bool isToday;
  final bool isFuture;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final status = log?.status;

    Color bg;
    Color border;
    Color textColor;
    IconData? icon;

    if (isFuture) {
      bg = Colors.transparent;
      border = AppColors.textSecondary.withValues(alpha: 0.1);
      textColor = AppColors.textSecondary.withValues(alpha: 0.3);
    } else if (status == HabitDayStatus.clean) {
      bg = AppColors.emerald.withValues(alpha: 0.18);
      border = AppColors.emerald;
      textColor = AppColors.emeraldDark;
      icon = Icons.check_rounded;
    } else if (status == HabitDayStatus.failed) {
      bg = AppColors.errorSoft.withValues(alpha: 0.12);
      border = AppColors.errorSoft.withValues(alpha: 0.7);
      textColor = AppColors.errorSoft;
      icon = Icons.close_rounded;
    } else {
      bg = Theme.of(context).brightness == Brightness.dark
          ? AppColors.charcoalElevated
          : Colors.white;
      border = isToday
          ? AppColors.gold
          : AppColors.textSecondary.withValues(alpha: 0.2);
      textColor = Theme.of(context).textTheme.bodyLarge?.color ?? Colors.black;
    }

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: border,
            width: isToday ? 2 : 1,
          ),
          boxShadow: status == HabitDayStatus.clean
              ? [
                  BoxShadow(
                    color: AppColors.emerald.withValues(alpha: 0.2),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '$day',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: textColor,
              ),
            ),
            if (icon != null)
              Icon(icon, size: 12, color: textColor)
                  .animate()
                  .scale(
                    begin: const Offset(0.5, 0.5),
                    end: const Offset(1, 1),
                    duration: 300.ms,
                    curve: Curves.easeOutBack,
                  ),
          ],
        ),
      ),
    );
  }
}
