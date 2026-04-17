import 'package:flutter/material.dart';

/// Palette Catppuccin Mocha-inspired
class AppColors {
  AppColors._();

  static const Color background   = Color(0xFF1E1E2E);
  static const Color surface      = Color(0xFF181825);
  static const Color surfaceAlt  = Color(0xFF313244);
  static const Color primary     = Color(0xFF89B4FA);
  static const Color text        = Color(0xFFCDD6F4);
  static const Color textMuted   = Color(0xFF6C7086);
  static const Color success     = Color(0xFFA6E3A1);
  static const Color error      = Color(0xFFF38BA8);
  static const Color warning     = Color(0xFFFAB387);
}

/// Typographie
class AppText {
  AppText._();

  static const TextStyle title      = TextStyle(color: AppColors.text, fontSize: 18, fontWeight: FontWeight.w600);
  static const TextStyle body       = TextStyle(color: AppColors.text, fontSize: 14);
  static const TextStyle bodyMuted  = TextStyle(color: AppColors.textMuted, fontSize: 12);
  static const TextStyle mono       = TextStyle(color: AppColors.text, fontFamily: 'monospace', fontSize: 13, height: 1.5);
  static const TextStyle button     = TextStyle(color: AppColors.background, fontSize: 14, fontWeight: FontWeight.w600);
}

/// Thème global
class AppTheme {
  AppTheme._();

  static ThemeData get dark => ThemeData.dark().copyWith(
    colorScheme: const ColorScheme.dark(
      primary:   AppColors.primary,
      surface:   AppColors.background,
      onSurface: AppColors.text,
    ),
    scaffoldBackgroundColor: AppColors.background,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.surface,
      foregroundColor: AppColors.text,
    ),
    popupMenuTheme: const PopupMenuThemeData(
      color: AppColors.surfaceAlt,
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.background,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.primary,
    ),
  );
}
