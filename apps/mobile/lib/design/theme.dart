import 'package:flutter/material.dart';
import 'tokens.dart';

/// Light-only theme matching the approved 85/10/5 design system (no dark mode in design).
ThemeData buildAppTheme() {
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: AppColors.bg,
    colorScheme: const ColorScheme.light(
      primary: AppColors.brand,
      onPrimary: AppColors.surface,
      secondary: AppColors.accent,
      onSecondary: AppColors.surface,
      surface: AppColors.surface,
      onSurface: AppColors.ink,
      error: AppColors.danger,
      onError: AppColors.surface,
    ),
  );

  return base.copyWith(
    textTheme: base.textTheme.copyWith(
      headlineLarge: AppTypeScale.display,
      headlineSmall: AppTypeScale.heading,
      bodyLarge: AppTypeScale.body,
      bodyMedium: AppTypeScale.bodyMuted,
      labelLarge: AppTypeScale.label,
      bodySmall: AppTypeScale.caption,
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: const BorderSide(color: AppColors.line),
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.surface,
      foregroundColor: AppColors.ink,
      elevation: 0,
      centerTitle: false,
    ),
  );
}
