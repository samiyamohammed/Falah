import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class TaqwaScoreBadge extends StatelessWidget {
  const TaqwaScoreBadge({
    super.key,
    required this.score,
    this.label = "Today's Taqwa Score",
  });

  final int score;
  final String label;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: isDark ? AppColors.goldGradient : AppColors.cardGradientDark,
        border: Border.all(
          color: AppColors.gold.withValues(alpha: isDark ? 0.4 : 0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.gold.withValues(alpha: isDark ? 0.15 : 0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: isDark
                        ? AppColors.forestDeep.withValues(alpha: 0.7)
                        : Colors.white70,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$score',
                  style: TextStyle(
                    color: isDark ? AppColors.forestDeep : Colors.white,
                    fontSize: 36,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.auto_awesome,
            color: isDark
                ? AppColors.forestDeep.withValues(alpha: 0.6)
                : AppColors.gold.withValues(alpha: 0.9),
            size: 32,
          ),
        ],
      ),
    );
  }
}
