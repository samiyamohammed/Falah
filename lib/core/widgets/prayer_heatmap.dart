import 'package:flutter/material.dart';
import '../../data/models/daily_log.dart';
import '../constants/app_colors.dart';

class PrayerHeatmap extends StatelessWidget {
  const PrayerHeatmap({super.key, required this.logs});

  final List<DailyLog> logs;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: logs.map((log) {
        final rate = log.prayersCompleted / 5;
        Color color;
        if (rate == 0) {
          color = Theme.of(context).brightness == Brightness.dark
              ? AppColors.charcoalElevated
              : Colors.grey.shade200;
        } else if (rate < 0.5) {
          color = AppColors.emerald.withValues(alpha: 0.3);
        } else if (rate < 1) {
          color = AppColors.emerald.withValues(alpha: 0.6);
        } else {
          color = AppColors.emerald;
        }
        return Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        );
      }).toList(),
    );
  }
}
