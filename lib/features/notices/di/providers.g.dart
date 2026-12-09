// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Overridden in `main()` with the real instance and in tests with mocks.

@ProviderFor(sharedPreferences)
final sharedPreferencesProvider = SharedPreferencesProvider._();

/// Overridden in `main()` with the real instance and in tests with mocks.

final class SharedPreferencesProvider
    extends
        $FunctionalProvider<
          SharedPreferences,
          SharedPreferences,
          SharedPreferences
        >
    with $Provider<SharedPreferences> {
  /// Overridden in `main()` with the real instance and in tests with mocks.
  SharedPreferencesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sharedPreferencesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sharedPreferencesHash();

  @$internal
  @override
  $ProviderElement<SharedPreferences> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SharedPreferences create(Ref ref) {
    return sharedPreferences(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SharedPreferences value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SharedPreferences>(value),
    );
  }
}

String _$sharedPreferencesHash() => r'1c2dd1a84771b17e16cc7c9461dd6736a2a28921';

@ProviderFor(localStorage)
final localStorageProvider = LocalStorageProvider._();

final class LocalStorageProvider
    extends
        $FunctionalProvider<
          LocalStorageService,
          LocalStorageService,
          LocalStorageService
        >
    with $Provider<LocalStorageService> {
  LocalStorageProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'localStorageProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$localStorageHash();

  @$internal
  @override
  $ProviderElement<LocalStorageService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  LocalStorageService create(Ref ref) {
    return localStorage(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LocalStorageService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LocalStorageService>(value),
    );
  }
}

String _$localStorageHash() => r'd3221cbf2706946fad367280e72045c3b5d9ad5b';

/// Debug-only switches shared by the mock API and the debug panel.

@ProviderFor(mockApiControls)
final mockApiControlsProvider = MockApiControlsProvider._();

/// Debug-only switches shared by the mock API and the debug panel.

final class MockApiControlsProvider
    extends
        $FunctionalProvider<MockApiControls, MockApiControls, MockApiControls>
    with $Provider<MockApiControls> {
  /// Debug-only switches shared by the mock API and the debug panel.
  MockApiControlsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'mockApiControlsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$mockApiControlsHash();

  @$internal
  @override
  $ProviderElement<MockApiControls> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  MockApiControls create(Ref ref) {
    return mockApiControls(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MockApiControls value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MockApiControls>(value),
    );
  }
}

String _$mockApiControlsHash() => r'750386b17a3ff803e21e09b1412b461fd92334f8';

@ProviderFor(noticeLocalDataSource)
final noticeLocalDataSourceProvider = NoticeLocalDataSourceProvider._();

final class NoticeLocalDataSourceProvider
    extends
        $FunctionalProvider<
          NoticeLocalDataSource,
          NoticeLocalDataSource,
          NoticeLocalDataSource
        >
    with $Provider<NoticeLocalDataSource> {
  NoticeLocalDataSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeLocalDataSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeLocalDataSourceHash();

  @$internal
  @override
  $ProviderElement<NoticeLocalDataSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  NoticeLocalDataSource create(Ref ref) {
    return noticeLocalDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticeLocalDataSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoticeLocalDataSource>(value),
    );
  }
}

String _$noticeLocalDataSourceHash() =>
    r'e2c94ecad49a82e12808dd24161be4dcf42244b8';

@ProviderFor(noticeMockApi)
final noticeMockApiProvider = NoticeMockApiProvider._();

final class NoticeMockApiProvider
    extends $FunctionalProvider<NoticeMockApi, NoticeMockApi, NoticeMockApi>
    with $Provider<NoticeMockApi> {
  NoticeMockApiProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeMockApiProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeMockApiHash();

  @$internal
  @override
  $ProviderElement<NoticeMockApi> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  NoticeMockApi create(Ref ref) {
    return noticeMockApi(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticeMockApi value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoticeMockApi>(value),
    );
  }
}

String _$noticeMockApiHash() => r'f49ed4873adb991e6cf7eefaaeac5f7f2f03c64f';

@ProviderFor(dio)
final dioProvider = DioProvider._();

final class DioProvider extends $FunctionalProvider<Dio, Dio, Dio>
    with $Provider<Dio> {
  DioProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dioProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dioHash();

  @$internal
  @override
  $ProviderElement<Dio> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Dio create(Ref ref) {
    return dio(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Dio value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Dio>(value),
    );
  }
}

String _$dioHash() => r'0b23bd8a3230527df5959920e7af7841ae049214';

@ProviderFor(noticeRemoteDataSource)
final noticeRemoteDataSourceProvider = NoticeRemoteDataSourceProvider._();

final class NoticeRemoteDataSourceProvider
    extends
        $FunctionalProvider<
          NoticeRemoteDataSource,
          NoticeRemoteDataSource,
          NoticeRemoteDataSource
        >
    with $Provider<NoticeRemoteDataSource> {
  NoticeRemoteDataSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeRemoteDataSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeRemoteDataSourceHash();

  @$internal
  @override
  $ProviderElement<NoticeRemoteDataSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  NoticeRemoteDataSource create(Ref ref) {
    return noticeRemoteDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticeRemoteDataSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoticeRemoteDataSource>(value),
    );
  }
}

String _$noticeRemoteDataSourceHash() =>
    r'd16e601e99bc2221d13b565fda3c7a6aaddd4d78';

@ProviderFor(noticeRepository)
final noticeRepositoryProvider = NoticeRepositoryProvider._();

final class NoticeRepositoryProvider
    extends
        $FunctionalProvider<
          NoticeRepository,
          NoticeRepository,
          NoticeRepository
        >
    with $Provider<NoticeRepository> {
  NoticeRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeRepositoryHash();

  @$internal
  @override
  $ProviderElement<NoticeRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  NoticeRepository create(Ref ref) {
    return noticeRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticeRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoticeRepository>(value),
    );
  }
}

String _$noticeRepositoryHash() => r'901d6e461d94a3a3d6d2483cbb132701634bccfa';

@ProviderFor(noticeUseCases)
final noticeUseCasesProvider = NoticeUseCasesProvider._();

final class NoticeUseCasesProvider
    extends $FunctionalProvider<NoticeUseCases, NoticeUseCases, NoticeUseCases>
    with $Provider<NoticeUseCases> {
  NoticeUseCasesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeUseCasesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeUseCasesHash();

  @$internal
  @override
  $ProviderElement<NoticeUseCases> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  NoticeUseCases create(Ref ref) {
    return noticeUseCases(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticeUseCases value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoticeUseCases>(value),
    );
  }
}

String _$noticeUseCasesHash() => r'82d6494374976295ec16045c56b9fc1cb38b0cd0';
