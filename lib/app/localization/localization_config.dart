import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../core/constants/app_constants.dart';

/// Easy Localization configuration: English + Bangla.
abstract final class LocalizationConfig {
  static const Locale fallbackLocale = Locale('en');

  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('bn'),
  ];

  static const String path = AppConstants.translationsPath;

  static Widget wrap(Widget child) {
    return EasyLocalization(
      supportedLocales: supportedLocales,
      path: path,
      fallbackLocale: fallbackLocale,
      useOnlyLangCode: true,
      child: child,
    );
  }
}
