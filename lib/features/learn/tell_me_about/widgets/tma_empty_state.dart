import 'package:flutter/material.dart';

import '../../../../core/constants/pillar.dart';
import '../../../../core/theme/app_colors.dart';

/// Shown when the chat is empty: centered soft-tint icon tile, title, hint.
class TmaEmptyState extends StatelessWidget {
  const TmaEmptyState({
    super.key,
    required this.title,
    required this.hint,
    this.theme = PillarTheme.learn,
  });

  final String title;
  final String hint;

  /// Pillar palette. Defaults to Learn so Tell Me About is unchanged;
  /// Task Helper passes PillarTheme.doIt.
  final PillarTheme theme;

  @override
  Widget build(BuildContext context) {
    final learn = theme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: learn.soft,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                Icons.lightbulb_outline,
                size: 40,
                color: learn.primary,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w500,
                color: learn.darkest,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              hint,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                height: 1.5,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
