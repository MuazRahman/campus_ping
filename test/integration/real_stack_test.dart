import 'package:campus_ping/core/constants/app_constants.dart';
import 'package:campus_ping/core/di/core_providers.dart';
import 'package:campus_ping/core/errors/failure.dart';
import 'package:campus_ping/core/network/network_status.dart';
import 'package:campus_ping/features/notices/data/datasources/notice_mock_api.dart';
import 'package:campus_ping/features/notices/di/providers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeNetworkStatus implements NetworkStatus {
  _FakeNetworkStatus({this.online = true});

  bool online;

  @override
  Future<bool> get isOnline async => online;
}

/// Exercises the real provider graph: bundled asset -> mock API -> Dio adapter
/// -> remote datasource -> repository -> SharedPreferences.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences preferences;
  late ProviderContainer container;

  ProviderContainer createContainer() {
    return ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        // Keep the real asset/Dio/repository path but drop the 5 s delay so
        // the test stays fast.
        noticeMockApiProvider.overrideWith(
          (ref) => NoticeMockApi(
            () => rootBundle.loadString(AppConstants.noticesAssetPath),
            controls: ref.watch(mockApiControlsProvider),
            loadDelay: Duration.zero,
            saveDelay: Duration.zero,
          ),
        ),
      ],
    );
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    preferences = await SharedPreferences.getInstance();
    container = createContainer();
  });

  tearDown(() => container.dispose());

  test('loads all 12 bundled notices through the real Dio stack', () async {
    final notices = await container.read(noticeUseCasesProvider).getNotices();

    expect(notices.length, 12);
    expect(notices.first.id, 'n_012');
    expect(notices.last.id, 'n_006');
    expect(notices.where((notice) => notice.isUnread).length, 6);
    expect(notices.every((notice) => notice.titleBn.isNotEmpty), isTrue);
  });

  test('read flags persist through the real storage implementation', () async {
    final useCases = container.read(noticeUseCasesProvider);

    await useCases.markNoticeAsRead('n_001');
    await useCases.markAllAsRead(<String>['n_003', 'n_007']);

    final flags = container.read(localStorageProvider).readFlags();
    expect(flags['n_001'], isTrue);
    expect(flags['n_003'], isTrue);
    expect(flags['n_007'], isTrue);
  });

  test(
    'unread state persists through the real storage implementation',
    () async {
      final useCases = container.read(noticeUseCasesProvider);

      await useCases.markNoticeAsUnread('n_002');

      expect(
        container.read(localStorageProvider).readFlags()['n_002'],
        isFalse,
      );

      final restarted = createContainer();
      addTearDown(restarted.dispose);
      final notices = await restarted.read(noticeUseCasesProvider).getNotices();
      expect(
        notices.firstWhere((notice) => notice.id == 'n_002').isRead,
        isFalse,
      );
    },
  );

  test('read state survives a restart (fresh provider container)', () async {
    await container.read(noticeUseCasesProvider).markNoticeAsRead('n_001');

    // A new container with the same on-disk preferences behaves like a fresh
    // app launch: the server seed says unread, local flags must win.
    final restarted = createContainer();
    addTearDown(restarted.dispose);

    final notices = await restarted.read(noticeUseCasesProvider).getNotices();
    final notice = notices.firstWhere((item) => item.id == 'n_001');
    expect(notice.isRead, isTrue);
  });

  test('the mock failure switch propagates through the real stack', () async {
    container.read(mockApiControlsProvider).failNextLoad = true;

    await expectLater(
      container.read(noticeUseCasesProvider).getNotices(),
      throwsA(isA<Exception>()),
    );
  });

  test('offline load fails and recovers after reconnecting', () async {
    final network = _FakeNetworkStatus(online: false);
    final offlineContainer = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        noticeMockApiProvider.overrideWith(
          (ref) => NoticeMockApi(
            () => rootBundle.loadString(AppConstants.noticesAssetPath),
            controls: ref.watch(mockApiControlsProvider),
            loadDelay: Duration.zero,
            saveDelay: Duration.zero,
          ),
        ),
        networkStatusProvider.overrideWithValue(network),
      ],
    );
    addTearDown(offlineContainer.dispose);

    await expectLater(
      offlineContainer.read(noticeUseCasesProvider).getNotices(),
      throwsA(
        isA<Failure>().having(
          (failure) => failure.kind,
          'kind',
          FailureKind.load,
        ),
      ),
    );

    network.online = true;

    final notices = await offlineContainer
        .read(noticeUseCasesProvider)
        .getNotices();
    expect(notices.length, 12);
  });
}
