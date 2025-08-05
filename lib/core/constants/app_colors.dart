import 'package:flutter/material.dart';

class AppColors {
  // Static base colors
  static const Color lightPrimary = Color(0xFFB582E8);
  static const Color darkPrimary = Color(0xFF7A49B3);
  static const Color lightBackground = Color(0xFFF5F5F5);
  static const Color darkBackground = Color(0xFF121212);
  static const Color lightSurface = Colors.white;
  static const Color darkSurface = Color(0xFF1E1E1E);
  static const Color error = Colors.red;
  static const Color grey= Colors.white38;
  static const Color textLight = Color(0xFF333333);
  static const Color textDark = Colors.white;
  static const Color textPrimary = Colors.black87;
  static const Color textSecondary = Colors.grey;
  static const Color white = Colors.white;
  // Theme-aware getters
  static Color primary(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkPrimary : darkPrimary;
  static Color icon(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? darkPrimary : lightPrimary;
  }

  static Color background(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkBackground : lightBackground;

  static Color surface(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkSurface : lightSurface;

  static Color text(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? textDark : textLight;
}
