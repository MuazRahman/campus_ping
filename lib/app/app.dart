import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'localization/localization_config.dart';
import 'router/app_router.dart';
import 'settings/theme_mode_provider.dart';
import 'theme/app_theme.dart';

/// Root widget: localization + MaterialApp.router + themes.
class CampusPingApp extends StatelessWidget {
  const CampusPingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return LocalizationConfig.wrap(const _CampusPingView());
  }
}

class _CampusPingView extends ConsumerWidget {
  const _CampusPingView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // System first; the header menu can override and persist the choice.
    final themeMode = ref.watch(themeModeControllerProvider);

    return MaterialApp.router(
      onGenerateTitle: (context) => 'app_name'.tr(),
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      routerConfig: AppRouter.router,
      locale: context.locale,
      supportedLocales: context.supportedLocales,
      localizationsDelegates: context.localizationDelegates,
    );
  }
}
