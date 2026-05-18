import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/providers/locale_provider.dart';
import '../../core/routing/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';

/// First-launch step 1 (brief §2.1): language picker. No reading required —
/// both options are shown in their own script. Selecting one immediately
/// switches the whole app, then advances to name entry.
class LanguagePickerScreen extends StatelessWidget {
  const LanguagePickerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeProvider = context.read<LocaleProvider>();

    Future<void> choose(Locale locale) async {
      await localeProvider.setLocale(locale);
      if (context.mounted) {
        Navigator.of(context).pushReplacementNamed(Routes.nameEntry);
      }
    }

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.appName,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.languagePickerTitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 36),
              _LanguageButton(
                label: l10n.languageEnglish,
                onTap: () => choose(LocaleProvider.english),
              ),
              const SizedBox(height: 16),
              _LanguageButton(
                label: l10n.languageUrdu,
                onTap: () => choose(LocaleProvider.urdu),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguageButton extends StatelessWidget {
  const _LanguageButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onTap,
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.card,
        foregroundColor: AppColors.textPrimary,
        minimumSize: const Size.fromHeight(64),
      ),
      child: Text(label),
    );
  }
}
