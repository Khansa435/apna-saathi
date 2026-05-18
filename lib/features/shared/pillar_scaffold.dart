import 'package:flutter/material.dart';

import '../../core/constants/pillar.dart';
import '../../core/theme/app_colors.dart';

/// Shared shell for the three pillar screens until their features are built.
/// Keeps the colour-coded identity (brief §2.2) and the calm one-thing-per-
/// screen layout (§2.7) consistent from day one. The back arrow direction
/// flips automatically with the locale (RTL) — no manual handling.
class PillarScaffold extends StatelessWidget {
  const PillarScaffold({
    super.key,
    required this.theme,
    required this.title,
    required this.subtitle,
    required this.placeholder,
  });

  final PillarTheme theme;
  final String title;
  final String subtitle;
  final String placeholder;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        // Colours the back arrow AND the title in the deep pillar shade so
        // each pillar screen reads as distinctly its own colour.
        foregroundColor: theme.darkest,
        title: Text(title, style: text.headlineMedium?.copyWith(
          color: theme.darkest,
        )),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                subtitle,
                style: text.titleMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 32),
              Expanded(
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: theme.soft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      placeholder,
                      style: text.titleMedium?.copyWith(
                        color: theme.darkest,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
