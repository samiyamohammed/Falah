import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../constants/app_colors.dart';
import '../constants/period_messages.dart';

class PeriodBanner extends StatelessWidget {
  const PeriodBanner({
    super.key,
    this.day,
    this.compact = false,
  });

  final int? day;
  final bool compact;

  static const periodColor = Color(0xFFB87D8E);
  static const periodColorSoft = Color(0xFF9E6B7A);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: compact ? null : const EdgeInsets.only(bottom: 16),
      padding: EdgeInsets.all(compact ? 12 : 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          colors: [
            periodColor.withValues(alpha: 0.18),
            periodColorSoft.withValues(alpha: 0.08),
          ],
        ),
        border: Border.all(color: periodColor.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.spa_outlined,
            color: periodColor,
            size: compact ? 22 : 28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  day != null
                      ? '${PeriodMessages.bannerTitle} · Day $day'
                      : PeriodMessages.bannerTitle,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: periodColor,
                    fontSize: compact ? 13 : 15,
                  ),
                ),
                if (!compact) ...[
                  const SizedBox(height: 6),
                  Text(
                    PeriodMessages.bannerBody,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.4,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? AppColors.textPrimary.withValues(alpha: 0.85)
                          : AppColors.textSecondaryLight,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(duration: 400.ms)
        .slideY(begin: -0.05, end: 0, curve: Curves.easeOut);
  }
}
