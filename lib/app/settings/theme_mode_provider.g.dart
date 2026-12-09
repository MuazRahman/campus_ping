// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'theme_mode_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Theme override selected from the header menu.
///
/// The default is [ThemeMode.system], so the operating system keeps driving
/// the theme until the student explicitly picks Light or Dark. The choice is
/// persisted, so it survives an app restart.

@ProviderFor(ThemeModeController)
final themeModeControllerProvider = ThemeModeControllerProvider._();

/// Theme override selected from the header menu.
///
/// The default is [ThemeMode.system], so the operating system keeps driving
/// the theme until the student explicitly picks Light or Dark. The choice is
/// persisted, so it survives an app restart.
final class ThemeModeControllerProvider
    extends $NotifierProvider<ThemeModeController, ThemeMode> {
  /// Theme override selected from the header menu.
  ///
  /// The default is [ThemeMode.system], so the operating system keeps driving
  /// the theme until the student explicitly picks Light or Dark. The choice is
  /// persisted, so it survives an app restart.
  ThemeModeControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'themeModeControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$themeModeControllerHash();

  @$internal
  @override
  ThemeModeController create() => ThemeModeController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ThemeMode value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ThemeMode>(value),
    );
  }
}

String _$themeModeControllerHash() =>
    r'a757b416d8c806457d9a2d8380b8c07a2b2ba5cd';

/// Theme override selected from the header menu.
///
/// The default is [ThemeMode.system], so the operating system keeps driving
/// the theme until the student explicitly picks Light or Dark. The choice is
/// persisted, so it survives an app restart.

abstract class _$ThemeModeController extends $Notifier<ThemeMode> {
  ThemeMode build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ThemeMode, ThemeMode>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ThemeMode, ThemeMode>,
              ThemeMode,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
