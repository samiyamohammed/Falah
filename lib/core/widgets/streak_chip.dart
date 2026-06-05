import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class StreakChip extends StatelessWidget {
  const StreakChip({
    super.key,
    required this.label,
    this.icon = Icons.local_fire_department,
  });

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.gold.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.gold),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.goldMuted,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
