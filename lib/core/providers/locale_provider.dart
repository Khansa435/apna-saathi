import 'package:flutter/material.dart';

import '../data/settings_repository.dart';

/// Owns the app-wide locale.
///
/// v1 is **English-only** — Urdu voice/UI is deferred to the v2 roadmap.
/// The locale is pinned to English at the source: every threaded `isUrdu`
/// resolves to `false` and no UI path can change it (the language picker
/// is parked and the home/settings toggles were removed). Kept as a
/// [ChangeNotifier] so existing `context.watch<LocaleProvider>()` call
/// sites compile unchanged.
///
/// v2 revert: restore the settings-driven constructor body + `_localeFor`
/// + a real `setLocale`, and re-add `urdu` to `supportedLocales`.
class LocaleProvider extends ChangeNotifier {
  // ignore: avoid_unused_constructor_parameters
  LocaleProvider(SettingsRepository settings);

  static const Locale english = Locale('en', 'US');
  static const Locale urdu = Locale('ur', 'PK'); // parked for v2

  final Locale _locale = english;
  Locale get locale => _locale;

  bool get isUrdu => false;

  /// v1 no-ops — locale is pinned to English. Kept so the parked language
  /// picker and any other caller still compile.
  Future<void> setLocale(Locale locale) async {}
  Future<void> toggle() async {}
}
