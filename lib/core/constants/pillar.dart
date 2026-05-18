import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// The three pillars. Order here is the exact home-screen order from
/// Project Brief §2.2: Learn, Do, Remember. The user navigates by colour,
/// so the palette is the source of truth, not the label.
enum Pillar { learn, doIt, remember }

/// Immutable colour set + route for a pillar. One place to look up
/// "what colour is Do", everywhere in the app.
@immutable
class PillarTheme {
  const PillarTheme({
    required this.pillar,
    required this.primary,
    required this.soft,
    required this.darkest,
    required this.route,
  });

  final Pillar pillar;
  final Color primary;
  final Color soft;
  final Color darkest;
  final String route;

  static const PillarTheme learn = PillarTheme(
    pillar: Pillar.learn,
    primary: AppColors.learnPrimary,
    soft: AppColors.learnSoft,
    darkest: AppColors.learnDarkest,
    route: '/learn',
  );

  static const PillarTheme doIt = PillarTheme(
    pillar: Pillar.doIt,
    primary: AppColors.doPrimary,
    soft: AppColors.doSoft,
    darkest: AppColors.doDarkest,
    route: '/do',
  );

  static const PillarTheme remember = PillarTheme(
    pillar: Pillar.remember,
    primary: AppColors.rememberPrimary,
    soft: AppColors.rememberSoft,
    darkest: AppColors.rememberDarkest,
    route: '/remember',
  );

  /// Home-screen order.
  static const List<PillarTheme> all = [learn, doIt, remember];

  static PillarTheme of(Pillar p) => switch (p) {
    Pillar.learn => learn,
    Pillar.doIt => doIt,
    Pillar.remember => remember,
  };
}
