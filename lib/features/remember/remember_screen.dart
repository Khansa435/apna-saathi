import 'package:flutter/material.dart';

import '../../core/constants/pillar.dart';
import '../shared/pillar_scaffold.dart';
import '../../l10n/app_localizations.dart';

/// Pillar 3 — Remember (یاد) → single feature Yaad. Shell only. Built last
/// (phase 4, §2.9) because it is fed by log entries Learn/Do write.
class RememberScreen extends StatelessWidget {
  const RememberScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PillarScaffold(
      theme: PillarTheme.remember,
      title: l10n.rememberTitle,
      subtitle: l10n.rememberSubtitle,
      placeholder: l10n.comingSoon,
    );
  }
}
