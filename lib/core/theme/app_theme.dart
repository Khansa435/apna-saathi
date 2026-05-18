import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_typography.dart';

/// Single source of ThemeData. Rebuilt when the locale changes so the
/// Urdu Nastaliq family is swapped in app-wide (brief §2.7).
///
/// Hard rules baked in here: no shadows, no gradients, no glows;
/// 12px card radius; 50% radius on round buttons; 44pt min tap targets.
abstract final class AppTheme {
  static ThemeData build({required bool isUrdu}) {
    final textTheme = AppTypography.textTheme(isUrdu: isUrdu);

    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.learnPrimary,
      brightness: Brightness.light,
      surface: AppColors.background,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      canvasColor: AppColors.background,
      textTheme: textTheme,
      fontFamily: isUrdu ? AppTypography.urduFontFamily : null,
      splashFactory: NoSplash.splashFactory, // calm, no flashy ripples

      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.headlineMedium,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),

      cardTheme: CardThemeData(
        color: AppColors.card,
        elevation: 0, // no shadows
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),

      // Minimum 44x44 tap targets everywhere.
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(44, 48),
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(44, 44),
          foregroundColor: AppColors.textPrimary,
          textStyle: textTheme.labelLarge,
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.card,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),

      dividerTheme: const DividerThemeData(
        color: AppColors.background,
        space: 1,
      ),
    );
  }
}
