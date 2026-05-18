import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/pillar.dart';
import '../../core/providers/user_provider.dart';
import '../../core/routing/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../dev/gemma_smoke_test_screen.dart';
import 'widgets/pillar_card.dart';

/// Home screen. Top to bottom: a small muted "Apna Saathi" brand mark, a
/// personalized "Hello, {name}" greeting, a short prompt, then the
/// colour-coded pillar cards in fixed order. English-only v1: NO mic, NO
/// language toggle, NO settings gear. Everything is reachable without
/// reading. (Remember pillar is hidden from the v1 UI — see [_PillarList].)
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = context.watch<UserProvider>();
    final greeting = user.hasName ? 'Hello, ${user.name}' : 'Hello, friend';

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // BLUE HEADER — first child of the Column, NOT inside Expanded.
            // Full-width, rounded bottom corners only.
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: AppColors.headerBlue,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(24),
                  bottomRight: Radius.circular(24),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 26),
              child: Center(
                // DEV ONLY: long-press the brand mark opens the Gemma
                // smoke test. Not in Routes, won't trigger on a tap.
                child: GestureDetector(
                  onLongPress: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const GemmaSmokeTestScreen(),
                    ),
                  ),
                  child: const Text(
                    'Apna Saathi',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: AppColors.background, // cream #FAF4EA
                      letterSpacing: 0.1,
                    ),
                  ),
                ),
              ),
            ),
            // Greeting + pillars block, vertically centred in the
            // remaining cream space (equal gap above and below).
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      greeting,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'What would you like to do?',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 36),
                    _PillarList(l10n: l10n),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PillarList extends StatelessWidget {
  const _PillarList({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    // Remember pillar hidden from v1 UI as accessibility decision —
    // visual clutter is harmful for users with intellectual disability
    // and dyslexia. Backend code preserved for v2 (Routes.remember and
    // RememberScreen are intact and reachable, just not surfaced here).
    final entries = <(PillarTheme, String, String)>[
      (PillarTheme.learn, l10n.learnTitle, Routes.learn),
      (PillarTheme.doIt, l10n.doTitle, Routes.doIt),
    ];

    return Column(
      children: [
        for (var i = 0; i < entries.length; i++) ...[
          if (i > 0) const SizedBox(height: 16),
          PillarCard(
            theme: entries[i].$1,
            title: entries[i].$2,
            onTap: () =>
                Navigator.of(context).pushNamed(entries[i].$3),
          ),
        ],
      ],
    );
  }
}
