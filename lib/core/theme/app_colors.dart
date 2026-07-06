import 'package:flutter/material.dart';

abstract final class AppColors {
  static const Color primary = Colors.green;
  static const Color systemGray6 = Color(0xFFF2F2F7);
  static const Color systemGray5 = Color(0xFFE5E5EA);
  static const Color danger = Color(0xFFE53935);

  static const Color deepNavy = Color(0xFF121824);
  static const Color offWhite = Color(0xFFF8F9FA);

  static const Color neonPink = Color(0xFFFF2D95);
  static const Color neonCyan = Color(0xFF00E5FF);
  static const Color neonBlue = Color(0xFF448AFF);

  static const Color glowGreen = Color(0xFF00E676);
  static const Color glowBlue = Color(0xFF448AFF);
  static const Color glowYellow = Color(0xFFFFD740);

  static const Color lightSurface = Color(0xFFF8F9FA);
  static const Color lightCardBorder = Color(0xFFE8EAED);

  static const Color darkSurface = Color(0xFF1E2433);
  static const Color darkCard = Color(0xFF262D3D);
  static const Color darkSurfaceContainer = Color(0xFF2A3245);
  static const Color darkScaffold = Color(0xFF121824);

  static const List<Color> neonGradient = [neonPink, neonCyan];

  static Color glowFor(String? matchType) {
    switch (matchType) {
      case 'exact_phone':
      case 'exact_name':
        return glowGreen;
      case 'fuzzy_name':
        return glowYellow;
      default:
        return glowBlue;
    }
  }
}
