import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n.dart';
import '../state/app_settings.dart';

Future<void> showLanguageSheet(
  BuildContext context,
  AppSettings settings,
) async {
  final selected = await showModalBottomSheet<AppLanguage>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (sheetContext) {
      final l10n = L10n.of(sheetContext);
      final textTheme = Theme.of(sheetContext).textTheme;
      final scheme = Theme.of(sheetContext).colorScheme;

      Widget tile({
        required AppLanguage value,
        required IconData icon,
        required String title,
        String? subtitle,
      }) {
        final isSelected = settings.language == value;
        return RadioListTile<AppLanguage>(
          value: value,
          selected: isSelected,
          selectedTileColor: scheme.primaryContainer.withValues(alpha: 0.55),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 8),
          secondary: Icon(icon),
          title: Text(
            title,
            style: textTheme.titleMedium?.copyWith(
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
          subtitle: subtitle == null
              ? null
              : Text(
                  subtitle,
                  style: textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
        );
      }

      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
              child: Text(
                l10n.chooseLanguage,
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            RadioGroup<AppLanguage>(
              groupValue: settings.language,
              onChanged: (value) {
                if (value == null) return;
                HapticFeedback.selectionClick();
                Navigator.of(sheetContext).pop(value);
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  tile(
                    value: AppLanguage.system,
                    icon: Icons.settings_suggest_outlined,
                    title: l10n.languageName(AppLanguage.system),
                    subtitle: l10n.languageSystemHint,
                  ),
                  const SizedBox(height: 4),
                  tile(
                    value: AppLanguage.arabic,
                    icon: Icons.language_rounded,
                    title: l10n.languageName(AppLanguage.arabic),
                  ),
                  const SizedBox(height: 4),
                  tile(
                    value: AppLanguage.english,
                    icon: Icons.translate_rounded,
                    title: l10n.languageName(AppLanguage.english),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );

  if (selected != null) {
    settings.setLanguage(selected);
  }
}
