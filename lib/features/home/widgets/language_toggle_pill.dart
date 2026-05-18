import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/providers/locale_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';

/// Language toggle pill — mockup 01. A single rounded pill split into two
/// equal segments. The active locale is dark (#2B2118) + white + w500; the
/// inactive is grey (#5F5E5A) on white. Tapping the inactive segment toggles
/// the locale and persists it via SettingsRepository (LocaleProvider).
///
/// In Urdu mode the segment order reverses (اردو left, English right) per the
/// mockup. We pin the Row to LTR and order the segments explicitly so the
/// app-wide RTL flip doesn't re-reverse our intended visual order.
class LanguageTogglePill extends StatelessWidget {
  const LanguageTogglePill({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeProvider = context.watch<LocaleProvider>();
    final isUrdu = localeProvider.isUrdu;

    final english = _Segment(
      label: l10n.languageEnglish,
      active: !isUrdu,
      onTap: isUrdu
          ? () => localeProvider.setLocale(LocaleProvider.english)
          : null,
    );
    final urdu = _Segment(
      label: l10n.languageUrdu,
      active: isUrdu,
      onTap: isUrdu
          ? null
          : () => localeProvider.setLocale(LocaleProvider.urdu),
    );

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: AppColors.hairline, width: 1),
        ),
        padding: const EdgeInsets.all(4),
        child: Row(
          children: isUrdu ? [urdu, english] : [english, urdu],
        ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Semantics(
        button: true,
        selected: active,
        label: label,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: Container(
            // Minimum 44pt tap target (brief §2.7).
            constraints: const BoxConstraints(minHeight: 44),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: active ? AppColors.textPrimary : Colors.transparent,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: active ? AppColors.card : AppColors.textSecondary,
                    fontWeight: active ? FontWeight.w500 : FontWeight.w400,
                  ),
            ),
          ),
        ),
      ),
    );
  }
}
