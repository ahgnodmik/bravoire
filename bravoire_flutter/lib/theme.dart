import 'package:flutter/material.dart';

/// Meta design system tokens (DESIGN-meta.md)
class AppColors {
  // Marketing primary button: ink-button black, on-ink-button white
  static const primary = Color(0xFF000000);
  // Selected/active fill: ink-deep — label switches to white (button-pill-tab-active)
  static const accent = Color(0xFF0A1317);
  // Stark white canvas
  static const bgFrom = Color(0xFFFFFFFF);
  static const bgTo = Color(0xFFFFFFFF);
  static const card = Color(0xFFFFFFFF);
  // surface-soft
  static const muted = Color(0xFFF1F4F7);
  // hairline-soft (cards/dividers)
  static const border = Color(0xFFDEE3E9);
  // hairline (inputs)
  static const hairline = Color(0xFFCED0D4);
  // ink — normal button/label text (black per spec)
  static const textPrimary = Color(0xFF1C1E21);
  // steel
  static const textSecondary = Color(0xFF5D6C7B);
  // critical
  static const destructive = Color(0xFFE41E3F);
  // cobalt — commerce/purchase CTA only
  static const cobalt = Color(0xFF0064E0);
  // fb-blue — focused form controls
  static const focusBlue = Color(0xFF1876F2);
}

ThemeData appTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.accent,
      primary: AppColors.primary,
      secondary: AppColors.accent,
      surface: AppColors.card,
    ),
    scaffoldBackgroundColor: Colors.transparent,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      foregroundColor: AppColors.textPrimary,
      titleTextStyle: TextStyle(
        color: AppColors.textPrimary,
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    ),
    cardTheme: CardThemeData(
      color: AppColors.card,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        disabledBackgroundColor: const Color(0xFFBCC0C4),
        disabledForegroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 44),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        // button pill — rounded.full
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.card,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.hairline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.hairline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.focusBlue, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    ),
    textTheme: const TextTheme(
      headlineMedium: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimary,
      ),
      bodyLarge: TextStyle(fontSize: 16, color: AppColors.textPrimary),
      bodyMedium: TextStyle(fontSize: 14, color: AppColors.textPrimary),
      bodySmall: TextStyle(fontSize: 12, color: AppColors.textSecondary),
    ),
  );
}
