import 'dart:convert';
import 'dart:io';

import 'package:campus_ping/app/theme/app_theme.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Synchronous file-backed loader so translations are available immediately
/// inside widget tests (no real asset IO timing involved).
class TestAssetLoader extends AssetLoader {
  const TestAssetLoader();

  @override
  Future<Map<String, dynamic>?> load(String path, Locale locale) async {
    final file = File('assets/translations/${locale.languageCode}.json');
    return jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
  }
}

/// Wraps [home] in the same localization + theme environment used by the app.
///
/// `overrides` is typed loosely because Riverpod 3 does not export `Override`
/// from `flutter_riverpod`; `.cast()` below infers the real list type.
Widget buildTestApp({
  required Widget home,
  Locale locale = const Locale('en'),
  List<Object> overrides = const <Object>[],
  ThemeMode themeMode = ThemeMode.light,
}) {
  return ProviderScope(
    overrides: overrides.cast(),
    child: EasyLocalization(
      supportedLocales: const <Locale>[Locale('en'), Locale('bn')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      startLocale: locale,
      useOnlyLangCode: true,
      saveLocale: false,
      assetLoader: const TestAssetLoader(),
      child: Builder(
        builder: (context) {
          return MaterialApp(
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: themeMode,
            locale: context.locale,
            supportedLocales: context.supportedLocales,
            localizationsDelegates: context.localizationDelegates,
            home: home,
          );
        },
      ),
    ),
  );
}
