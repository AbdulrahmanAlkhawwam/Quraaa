import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../constants/storage_keys.dart';
import '../di/injection_container.dart';
import '../localization/localization_constants.dart';
import '../localization/supported_locales.dart';
import '../services/storage_service.dart';
import 'preference_selection_bottom_sheet.dart';

class LanguageBottomSheet {
  LanguageBottomSheet._();

  static Future<void> show(BuildContext context) async {
    final Locale? selected = await PreferenceSelectionBottomSheet.show<Locale>(
      context,
      title: LocalizationConstants.settingsLanguageTitleKey.tr(),
      subtitle: LocalizationConstants.settingsLanguageSubtitleKey.tr(),
      selectedValue: context.locale,
      options: <PreferenceSelectionOption<Locale>>[
        PreferenceSelectionOption<Locale>(
          value: SupportedLocales.english,
          title: LocalizationConstants.settingsLanguageEnglishKey.tr(),
          subtitle: LocalizationConstants.settingsLanguageEnglishDescKey.tr(),
          leadingIcon: Icons.language_rounded,
        ),
        PreferenceSelectionOption<Locale>(
          value: SupportedLocales.arabic,
          title: LocalizationConstants.settingsLanguageArabicKey.tr(),
          subtitle: LocalizationConstants.settingsLanguageArabicDescKey.tr(),
          leadingIcon: Icons.language_rounded,
        ),
      ],
    );

    if (selected == null || !context.mounted) {
      return;
    }

    // Saved first: screens reload on the locale change and read this value.
    await sl<StorageService>().setString(
      StorageKeys.userLanguage,
      selected.languageCode,
    );
    if (!context.mounted) return;
    await context.setLocale(selected);
  }
}
