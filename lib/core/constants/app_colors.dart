import 'package:flutter/material.dart';

/// Palette inspired by the Falah app icon — deep forest green & metallic gold.
class AppColors {
  // Forest greens (icon background)
  static const forestDeep = Color(0xFF013220);
  static const forest = Color(0xFF0B3D2E);
  static const forestMid = Color(0xFF124D3A);
  static const forestLight = Color(0xFF1A5C47);
  static const forestGlow = Color(0xFF0F5240);

  // Legacy aliases used across the app
  static const emerald = forestLight;
  static const emeraldLight = Color(0xFF2A7A62);
  static const emeraldDark = forest;

  // Gold accents (icon calligraphy & arch)
  static const gold = Color(0xFFD4AF37);
  static const goldLight = Color(0xFFE8C547);
  static const goldMuted = Color(0xFFB8962E);
  static const goldGlow = Color(0xFFF5D061);

  // Surfaces
  static const charcoal = forestDeep;
  static const charcoalSurface = forestMid;
  static const charcoalElevated = forestLight;
  static const offWhite = Color(0xFFF8F6F0);
  static const softGray = Color(0xFFEEF2EF);
  static const cream = Color(0xFFFAF7F0);

  // Text
  static const textPrimary = Color(0xFFF8F6F0);
  static const textSecondary = Color(0xFFA8B5AD);
  static const textSecondaryLight = Color(0xFF5C6B63);

  // Semantic
  static const success = Color(0xFF3DAB7A);
  static const errorSoft = Color(0xFFC75B5B);

  static const backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [forestDeep, forest, forestGlow],
    stops: [0.0, 0.55, 1.0],
  );

  static const backgroundGradientLight = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [cream, softGray, Color(0xFFE4EDE8)],
    stops: [0.0, 0.5, 1.0],
  );

  static const goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [goldGlow, gold, goldMuted],
  );

  static const cardGradientDark = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF1A5C47),
      Color(0xFF124D3A),
    ],
  );
}
