import 'package:flutter/material.dart';

/// App color tokens inspired by Berlioz / La La Land twilight aesthetics.
abstract final class AppColors {
  static const Color primary = Color(0xFF7209B7);
  static const Color primaryDark = Color(0xFF560BAD);
  static const Color secondary = Color(0xFF4361EE);
  static const Color accent = Color(0xFFF72585);
  static const Color magenta = Color(0xFFB5179E);
  static const Color indigo = Color(0xFF3A0CA3);
  static const Color skyBlue = Color(0xFF4895EF);
  static const Color cyanGlow = Color(0xFF4CC9F0);

  static const Color background = Color(0xFFFDF8FF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color glassWhite = Color(0xA6FFFFFF);
  static const Color glassBorder = Color(0xCCFFFFFF);
  static const Color glassShadow = Color(0x143A0CA3);
  static const Color textPrimary = Color(0xFF1E1B4B);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color success = Color(0xFF10B981);
  static const Color error = Color(0xFFF43F5E);
  static const Color warning = Color(0xFFF59E0B);

  static const LinearGradient lightMeshGradient = LinearGradient(
    colors: [
      Color(0xFFFCE7F3),
      Color(0xFFF3E8FF),
      Color(0xFFE0F2FE),
      Color(0xFFFDF4FF),
    ],
    stops: [0.0, 0.35, 0.7, 1.0],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}


