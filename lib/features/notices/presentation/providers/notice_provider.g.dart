// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Main notice controller.
///
/// Owns fetching, filtering, expansion, optimistic read updates, rollback,
/// retry and concurrency protection. Widgets only call these methods.

@ProviderFor(NoticeNotifier)
final noticeProvider = NoticeNotifierProvider._();

/// Main notice controller.
///
/// Owns fetching, filtering, expansion, optimistic read updates, rollback,
/// retry and concurrency protection. Widgets only call these methods.
final class NoticeNotifierProvider
    extends $NotifierProvider<NoticeNotifier, NoticeState> {
  /// Main notice controller.
  ///
  /// Owns fetching, filtering, expansion, optimistic read updates, rollback,
  /// retry and concurrency protection. Widgets only call these methods.
  NoticeNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeNotifierHash();

  @$internal
  @override
  NoticeNotifier create() => NoticeNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticeState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoticeState>(value),
    );
  }
}

String _$noticeNotifierHash() => r'd9db448055a5c0f58976b0e828de9ce27ac3450e';

/// Main notice controller.
///
/// Owns fetching, filtering, expansion, optimistic read updates, rollback,
/// retry and concurrency protection. Widgets only call these methods.

abstract class _$NoticeNotifier extends $Notifier<NoticeState> {
  NoticeState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<NoticeState, NoticeState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<NoticeState, NoticeState>,
              NoticeState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
