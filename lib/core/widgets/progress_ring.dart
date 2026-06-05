import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.progress,
    this.size = 160,
    this.strokeWidth = 12,
    this.child,
    this.color,
  });

  final double progress;
  final double size;
  final double strokeWidth;
  final Widget? child;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ringColor = color ?? (isDark ? AppColors.gold : AppColors.forest);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: progress.clamp(0, 1)),
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: size,
                height: size,
                child: CircularProgressIndicator(
                  value: value,
                  strokeWidth: strokeWidth,
                  strokeCap: StrokeCap.round,
                  backgroundColor: isDark
                      ? AppColors.forestLight.withValues(alpha: 0.4)
                      : Colors.grey.shade200,
                  color: ringColor,
                ),
              ),
              child ??
                  Text(
                    '${(value * 100).round()}%',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: isDark ? AppColors.gold : null,
                        ),
                  ),
            ],
          ),
        );
      },
    );
  }
}
