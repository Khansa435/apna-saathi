import 'package:flutter/material.dart';

/// Exact palette from Project Brief §2.7. These values are non-negotiable —
/// do not introduce shades, gradients, or glows outside this file.
abstract final class AppColors {
  // Surface
  static const Color background = Color(0xFFFAF4EA); // warm cream
  static const Color card = Color(0xFFFFFFFF);
  static const Color hairline = Color(0xFFE8E5DD); // thin borders (lang pill)
  static const Color headerBlue = Color(0xFF185FA5); // home header band

  // Text
  static const Color textPrimary = Color(0xFF2B2118);
  static const Color textSecondary = Color(0xFF5F5E5A);

  // Learn — teal
  static const Color learnPrimary = Color(0xFF0F6E56);
  static const Color learnSoft = Color(0xFFE1F5EE);
  static const Color learnDarkest = Color(0xFF085041);
  static const Color learnSoftEdge = Color(0xFFC9E8DC); // step-speaker border

  // Do — coral
  static const Color doPrimary = Color(0xFFC95B3F);
  static const Color doSoft = Color(0xFFFAECE7);
  static const Color doDarkest = Color(0xFF712B13);

  // Remember — amber
  static const Color rememberPrimary = Color(0xFFBA7517);
  static const Color rememberSoft = Color(0xFFFAEEDA);
  static const Color rememberDarkest = Color(0xFF633806);
}
