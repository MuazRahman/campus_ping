import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../settings/theme_mode_provider.dart';
import '../theme/app_colors.dart';

/// Overflow menu in the notices header: theme mode + language.
///
/// Both options mirror the values the app already supports (system theme,
/// English/Bangla). Selecting a language uses Easy Localization, which
/// persists the choice and rebuilds the tree in place.
class SettingsMenuButton extends ConsumerWidget {
  const SettingsMenuButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeControllerProvider);
    final controller = ref.read(themeModeControllerProvider.notifier);
    final languageCode = context.locale.languageCode;

    return PopupMenuButton<_SettingsAction>(
      tooltip: 'settings'.tr(),
      icon: const Icon(Icons.more_vert),
      onSelected: (action) async {
        switch (action) {
          case _SettingsAction.themeSystem:
            await controller.select(ThemeMode.system);
          case _SettingsAction.themeLight:
            await controller.select(ThemeMode.light);
          case _SettingsAction.themeDark:
            await controller.select(ThemeMode.dark);
          case _SettingsAction.languageEnglish:
            await context.setLocale(const Locale('en'));
          case _SettingsAction.languageBangla:
            await context.setLocale(const Locale('bn'));
        }
      },
      itemBuilder: (context) => <PopupMenuEntry<_SettingsAction>>[
        _SectionLabel('settings_theme'.tr()),
        CheckedPopupMenuItem<_SettingsAction>(
          value: _SettingsAction.themeSystem,
          checked: themeMode == ThemeMode.system,
          child: Text('theme_system'.tr()),
        ),
        CheckedPopupMenuItem<_SettingsAction>(
          value: _SettingsAction.themeLight,
          checked: themeMode == ThemeMode.light,
          child: Text('theme_light'.tr()),
        ),
        CheckedPopupMenuItem<_SettingsAction>(
          value: _SettingsAction.themeDark,
          checked: themeMode == ThemeMode.dark,
          child: Text('theme_dark'.tr()),
        ),
        const PopupMenuDivider(),
        _SectionLabel('settings_language'.tr()),
        CheckedPopupMenuItem<_SettingsAction>(
          value: _SettingsAction.languageEnglish,
          checked: languageCode == 'en',
          child: Text('language_english'.tr()),
        ),
        CheckedPopupMenuItem<_SettingsAction>(
          value: _SettingsAction.languageBangla,
          checked: languageCode == 'bn',
          child: Text('language_bangla'.tr()),
        ),
      ],
    );
  }
}

enum _SettingsAction {
  themeSystem,
  themeLight,
  themeDark,
  languageEnglish,
  languageBangla,
}

class _SectionLabel extends PopupMenuItem<_SettingsAction> {
  _SectionLabel(String label)
    : super(
        enabled: false,
        height: 32,
        child: Builder(
          builder: (context) => Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: context.colors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
}
