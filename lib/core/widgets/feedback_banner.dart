import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../constants/app_colors.dart';

enum FeedbackTone { success, setback, neutral }

class FeedbackBanner extends StatelessWidget {
  const FeedbackBanner({
    super.key,
    required this.message,
    required this.tone,
    this.onDismiss,
  });

  final String message;
  final FeedbackTone tone;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final (color, icon, bg) = switch (tone) {
      FeedbackTone.success => (
          AppColors.emerald,
          Icons.celebration_rounded,
          AppColors.emerald.withValues(alpha: 0.12),
        ),
      FeedbackTone.setback => (
          const Color(0xFFB45309),
          Icons.self_improvement_rounded,
          const Color(0xFFB45309).withValues(alpha: 0.1),
        ),
      FeedbackTone.neutral => (
          AppColors.gold,
          Icons.info_outline,
          AppColors.gold.withValues(alpha: 0.1),
        ),
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                height: 1.45,
                fontWeight: FontWeight.w500,
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.white
                    : AppColors.charcoal,
              ),
            ),
          ),
          if (onDismiss != null)
            IconButton(
              onPressed: onDismiss,
              icon: const Icon(Icons.close, size: 18),
              visualDensity: VisualDensity.compact,
            ),
        ],
      ),
    )
        .animate()
        .fadeIn(duration: 350.ms)
        .slideY(begin: -0.15, end: 0, curve: Curves.easeOutBack)
        .shake(
          hz: 2,
          duration: tone == FeedbackTone.setback ? 500.ms : 0.ms,
          rotation: tone == FeedbackTone.setback ? 0.02 : 0,
        );
  }
}
