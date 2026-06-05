import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// Wraps screens with the icon-inspired radial forest-green background.
class FalahBackground extends StatelessWidget {
  const FalahBackground({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        gradient: isDark
            ? AppColors.backgroundGradient
            : AppColors.backgroundGradientLight,
      ),
      child: child,
    );
  }
}
