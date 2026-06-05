import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../data/models/bad_habit.dart';
import '../constants/app_colors.dart';

class HabitWeekStrip extends StatelessWidget {
  const HabitWeekStrip({
    super.key,
    required this.days,
    this.size = 28,
  });

  final List<HabitDayLog?> days;
  final double size;

  @override
  Widget build(BuildContext context) {
    const labels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(days.length, (i) {
        final log = days[i];
        final status = log?.status;
        final (color, icon) = switch (status) {
          HabitDayStatus.clean => (AppColors.emerald, Icons.check_rounded),
          HabitDayStatus.failed => (AppColors.errorSoft.withValues(alpha: 0.85), Icons.close_rounded),
          null => (AppColors.textSecondary.withValues(alpha: 0.2), null),
        };

        return Column(
          children: [
            Text(
              labels[i % 7],
              style: TextStyle(
                fontSize: 10,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: status == null
                    ? color
                    : color.withValues(alpha: status == HabitDayStatus.clean ? 0.18 : 0.14),
                shape: BoxShape.circle,
                border: Border.all(
                  color: status == null
                      ? color
                      : color.withValues(alpha: 0.6),
                  width: status == null ? 1.5 : 2,
                ),
                boxShadow: status == HabitDayStatus.clean
                    ? [
                        BoxShadow(
                          color: AppColors.emerald.withValues(alpha: 0.25),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: icon != null
                  ? Icon(icon, size: 14, color: color)
                  : null,
            ).animate(target: status == HabitDayStatus.clean ? 1 : 0).scale(
                  begin: const Offset(0.85, 0.85),
                  end: const Offset(1, 1),
                  duration: 350.ms,
                  curve: Curves.easeOutBack,
                ),
          ],
        );
      }),
    );
  }
}
