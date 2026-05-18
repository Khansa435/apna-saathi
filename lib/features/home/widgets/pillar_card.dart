import 'package:flutter/material.dart';

import '../../../core/constants/pillar.dart';
import '../../../core/theme/app_colors.dart';

/// One large, tappable pillar card. Colour-coded and consistent app-wide so
/// the user navigates by colour, not by reading the label (brief §2.2).
/// One concept per card; generous spacing; no shadow/gradient (brief §2.7).
class PillarCard extends StatelessWidget {
  const PillarCard({
    super.key,
    required this.theme,
    required this.title,
    required this.onTap,
  });

  final PillarTheme theme;
  final String title;
  final VoidCallback onTap;

  /// Material icon per pillar — mirrors mockup 01 (💡 / ✋ / 🔖).
  static IconData iconFor(Pillar p) => switch (p) {
        Pillar.learn => Icons.lightbulb_outline,
        Pillar.doIt => Icons.front_hand,
        Pillar.remember => Icons.bookmark_outline,
      };

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      label: title,
      child: Material(
        color: theme.soft,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Ink(
            decoration: BoxDecoration(
              color: theme.soft,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 22,
              ),
              child: Row(
                children: [
                  // Rounded-square icon tile — the primary nav cue.
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: theme.primary,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      iconFor(theme.pillar),
                      size: 32,
                      color: AppColors.card,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      title,
                      style: text.titleLarge?.copyWith(
                        color: theme.darkest,
                        fontSize: 24,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
