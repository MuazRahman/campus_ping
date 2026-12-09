import 'package:campus_ping/core/constants/app_constants.dart';
import 'package:campus_ping/features/notices/data/datasources/notice_mock_api.dart';
import 'package:campus_ping/features/notices/di/providers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Exercises the real provider graph: bundled asset -> mock API -> Dio adapter
/// -> remote datasource -> repository -> SharedPreferences.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer container;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final preferences = await SharedPreferences.getInstance();

    container = ProviderContainer(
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

  test('the mock failure switch propagates through the real stack', () async {
    container.read(mockApiControlsProvider).failNextLoad = true;

    await expectLater(
      container.read(noticeUseCasesProvider).getNotices(),
      throwsA(isA<Exception>()),
    );
  });
}
