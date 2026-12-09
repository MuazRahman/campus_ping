import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/constants/app_constants.dart';
import '../../core/di/core_providers.dart';

part 'theme_mode_provider.g.dart';

/// Theme override selected from the header menu.
///
/// The default is [ThemeMode.system], so the operating system keeps driving
/// the theme until the student explicitly picks Light or Dark. The choice is
/// persisted, so it survives an app restart.
@Riverpod(keepAlive: true)
class ThemeModeController extends _$ThemeModeController {
  @override
  ThemeMode build() {
    final stored = ref
        .watch(sharedPreferencesProvider)
        .getString(AppConstants.themeModeKey);
    return switch (stored) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> select(ThemeMode mode) async {
    if (state == mode) return;
    state = mode;
    await ref
        .read(sharedPreferencesProvider)
        .setString(AppConstants.themeModeKey, mode.name);
  }
}
