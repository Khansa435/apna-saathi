import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Typography rules from Project Brief §2.7:
///  - Two weights ONLY: 400 regular, 500 medium.
///  - Body minimum 13px; important labels 16–20px.
///  - Sentence case always (enforced in copy, not code).
///  - Urdu uses a Nastaliq-style family; graceful fallback if not bundled.
abstract final class AppTypography {
  /// Applied only when locale is Urdu. If the .ttf is not yet bundled,
  /// Flutter falls back to the platform Urdu font — acceptable per brief.
  static const String urduFontFamily = 'NotoNastaliqUrdu';

  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;

  /// Builds a text theme. Pass [isUrdu] so the Nastaliq family is applied
  /// app-wide via theme (never per-string) when the locale is Urdu.
  static TextTheme textTheme({required bool isUrdu}) {
    final String? family = isUrdu ? urduFontFamily : null;

    TextStyle base(double size, FontWeight weight, Color color) => TextStyle(
      fontFamily: family,
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: 1.35,
    );

    return TextTheme(
      // Pillar / screen titles
      headlineMedium: base(24, medium, AppColors.textPrimary),
      // Card titles, important labels (16–20px band)
      titleLarge: base(20, medium, AppColors.textPrimary),
      titleMedium: base(16, medium, AppColors.textPrimary),
      // Body
      bodyLarge: base(16, regular, AppColors.textPrimary),
      bodyMedium: base(14, regular, AppColors.textPrimary),
      // Smallest allowed (13px floor)
      bodySmall: base(13, regular, AppColors.textSecondary),
      // Button text
      labelLarge: base(18, medium, AppColors.textPrimary),
    );
  }
}
