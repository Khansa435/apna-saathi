import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// Settings. v1 is English-only (Urdu deferred to v2), so the language
/// selector that previously lived here was removed. The screen is kept
/// (still routed) as a placeholder for v2 settings.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: const SafeArea(child: SizedBox.shrink()),
    );
  }
}
