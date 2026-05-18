import 'package:flutter/material.dart';

import '../../features/do/do_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/learn/learn_screen.dart';
import '../../features/onboarding/language_picker_screen.dart';
import '../../features/onboarding/name_entry_screen.dart';
import '../../features/remember/remember_screen.dart';
import '../../features/settings/settings_screen.dart';

/// Named routes. Navigation is predictable and explicit (brief §1.4:
/// "the same gesture always does the same thing"). No hidden routes,
/// no gestural shortcuts.
abstract final class Routes {
  static const languagePicker = '/language';
  static const nameEntry = '/name';
  static const home = '/home';
  static const settings = '/settings';
  static const learn = '/learn';
  static const doIt = '/do';
  static const remember = '/remember';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final Widget Function(BuildContext) builder = switch (settings.name) {
      languagePicker => (_) => const LanguagePickerScreen(),
      nameEntry => (_) => const NameEntryScreen(),
      home => (_) => const HomeScreen(),
      Routes.settings => (_) => const SettingsScreen(),
      learn => (_) => const LearnScreen(),
      doIt => (_) => const DoScreen(),
      remember => (_) => const RememberScreen(),
      _ => (_) => const HomeScreen(),
    };
    // ~200ms cap on animation per brief §2.7 accessibility rule.
    return PageRouteBuilder(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 200),
      reverseTransitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (context, _, __) => builder(context),
      transitionsBuilder: (_, animation, __, child) =>
          FadeTransition(opacity: animation, child: child),
    );
  }
}
