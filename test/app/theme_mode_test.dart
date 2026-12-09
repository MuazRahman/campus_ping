import 'package:campus_ping/app/settings/theme_mode_provider.dart';
import 'package:campus_ping/core/constants/app_constants.dart';
import 'package:campus_ping/core/di/core_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences preferences;
  late ProviderContainer container;

  ProviderContainer createContainer() {
    return ProviderContainer(
      overrides: <Object>[
        sharedPreferencesProvider.overrideWithValue(preferences),
      ].cast(),
    );
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    preferences = await SharedPreferences.getInstance();
    container = createContainer();
  });

  tearDown(() => container.dispose());

  test('defaults to ThemeMode.system', () {
    expect(container.read(themeModeControllerProvider), ThemeMode.system);
  });

  test('selecting a mode updates state and persists it', () async {
    await container
        .read(themeModeControllerProvider.notifier)
        .select(ThemeMode.dark);

    expect(container.read(themeModeControllerProvider), ThemeMode.dark);
    expect(preferences.getString(AppConstants.themeModeKey), 'dark');

    final restarted = createContainer();
    addTearDown(restarted.dispose);
    expect(restarted.read(themeModeControllerProvider), ThemeMode.dark);
  });

  test('returning to system clears the explicit override', () async {
    final controller = container.read(themeModeControllerProvider.notifier);
    await controller.select(ThemeMode.light);
    await controller.select(ThemeMode.system);

    expect(container.read(themeModeControllerProvider), ThemeMode.system);
    expect(preferences.getString(AppConstants.themeModeKey), 'system');
  });
}
