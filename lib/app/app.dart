import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'localization/localization_config.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

/// Root widget: localization + MaterialApp.router + themes.
class CampusPingApp extends StatelessWidget {
  const CampusPingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return LocalizationConfig.wrap(const _CampusPingView());
  }
}

class _CampusPingView extends StatelessWidget {
  const _CampusPingView();

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      onGenerateTitle: (context) => 'app_name'.tr(),
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: AppRouter.router,
      locale: context.locale,
      supportedLocales: context.supportedLocales,
      localizationsDelegates: context.localizationDelegates,
    );
  }
}
