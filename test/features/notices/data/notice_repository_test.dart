import 'dart:io';

import 'package:campus_ping/core/errors/failure.dart';
import 'package:campus_ping/core/network/dio_client.dart';
import 'package:campus_ping/core/network/mock_api_adapter.dart';
import 'package:campus_ping/core/network/network_status.dart';
import 'package:campus_ping/core/storage/local_storage_service.dart';
import 'package:campus_ping/features/notices/data/datasources/mock_api_controls.dart';
import 'package:campus_ping/features/notices/data/datasources/notice_local_datasource.dart';
import 'package:campus_ping/features/notices/data/datasources/notice_mock_api.dart';
import 'package:campus_ping/features/notices/data/datasources/notice_remote_datasource.dart';
import 'package:campus_ping/features/notices/data/repositories/notice_repository_impl.dart';
import 'package:campus_ping/features/notices/domain/entities/notice.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeNetworkStatus implements NetworkStatus {
  bool online = true;

  @override
  Future<bool> get isOnline async => online;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late LocalStorageService storage;
  late MockApiControls controls;
  late NoticeRepositoryImpl repository;
  late _FakeNetworkStatus network;
  late String seedJson;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final preferences = await SharedPreferences.getInstance();
    storage = LocalStorageService(preferences);
    seedJson = File('assets/data/notices.json').readAsStringSync();
    controls = MockApiControls();
    network = _FakeNetworkStatus();

    final api = NoticeMockApi(
      () async => seedJson,
      controls: controls,
      loadDelay: Duration.zero,
      saveDelay: Duration.zero,
    );
    final dio = createMockDio(MockApiAdapter(api));

    repository = NoticeRepositoryImpl(
      NoticeRemoteDataSource(dio),
      NoticeLocalDataSource(storage, () async => seedJson),
      networkStatus: network,
    );
  });

  Notice byId(List<Notice> notices, String id) =>
      notices.firstWhere((notice) => notice.id == id);

  test('fetches all 12 notices, newest first', () async {
    final notices = await repository.getNotices();

    expect(notices.length, 12);
    expect(notices.first.id, 'n_012');
    expect(notices.last.id, 'n_006');
    expect(notices.where((notice) => notice.isUnread).length, 6);
    expect(notices.every((notice) => notice.titleBn.isNotEmpty), isTrue);
  });

  test('offline load fails and recovers after reconnecting', () async {
    network.online = false;

    await expectLater(
      repository.getNotices(),
      throwsA(
        isA<Failure>().having(
          (failure) => failure.kind,
          'kind',
          FailureKind.load,
        ),
      ),
    );
    await expectLater(
      repository.refreshNotices(),
      throwsA(
        isA<Failure>().having(
          (failure) => failure.kind,
          'kind',
          FailureKind.refresh,
        ),
      ),
    );

    network.online = true;

    final notices = await repository.getNotices();
    expect(notices.length, 12);
  });

  test('offline save fails and leaves stored flags untouched', () async {
    network.online = false;

    await expectLater(
      repository.markNoticeAsRead('n_001'),
      throwsA(
        isA<Failure>()
            .having((failure) => failure.kind, 'kind', FailureKind.save)
            .having((failure) => failure.noticeId, 'noticeId', 'n_001')
            .having((failure) => failure.targetRead, 'targetRead', true),
      ),
    );
    await expectLater(
      repository.markAllAsRead(<String>['n_001']),
      throwsA(
        isA<Failure>().having(
          (failure) => failure.kind,
          'kind',
          FailureKind.bulkSave,
        ),
      ),
    );
    expect(storage.readFlags(), isEmpty);

    network.online = true;
    await repository.markNoticeAsRead('n_001');
    expect(storage.readFlags()['n_001'], isTrue);
  });

  test('local read flags are authoritative over the server values', () async {
    await storage.saveReadFlags(<String, bool>{'n_001': true, 'n_002': false});

    final notices = await repository.getNotices();

    expect(byId(notices, 'n_001').isRead, isTrue);
    expect(byId(notices, 'n_002').isRead, isFalse);
  });

  test('saving a notice as read persists the flag', () async {
    await repository.markNoticeAsRead('n_001');

    expect(storage.readFlags()['n_001'], isTrue);
    final notices = await repository.getNotices();
    expect(byId(notices, 'n_001').isRead, isTrue);
  });

  test('saving a notice as unread persists the false flag', () async {
    await repository.markNoticeAsUnread('n_002');

    expect(storage.readFlags()['n_002'], isFalse);
    final notices = await repository.getNotices();
    expect(byId(notices, 'n_002').isRead, isFalse);
  });

  test('failed single save throws a save failure and keeps flags', () async {
    controls.failNextSingleSave = true;

    await expectLater(
      repository.markNoticeAsRead('n_001'),
      throwsA(
        isA<Failure>()
            .having((f) => f.kind, 'kind', FailureKind.save)
            .having((f) => f.targetRead, 'targetRead', true),
      ),
    );
    expect(storage.readFlags(), isEmpty);
  });

  test('failed unread save throws and keeps the previous flags', () async {
    controls.failNextSingleSave = true;

    await expectLater(
      repository.markNoticeAsUnread('n_002'),
      throwsA(
        isA<Failure>()
            .having((f) => f.kind, 'kind', FailureKind.save)
            .having((f) => f.targetRead, 'targetRead', false),
      ),
    );
    expect(storage.readFlags(), isEmpty);
  });

  test('bulk save persists every id', () async {
    await repository.markAllAsRead(<String>['n_001', 'n_003']);

    expect(storage.readFlags()['n_001'], isTrue);
    expect(storage.readFlags()['n_003'], isTrue);
  });

  test('failed bulk save throws and persists nothing', () async {
    controls.failNextBulkSave = true;

    await expectLater(
      repository.markAllAsRead(<String>['n_001']),
      throwsA(
        isA<Failure>().having((f) => f.kind, 'kind', FailureKind.bulkSave),
      ),
    );
    expect(storage.readFlags(), isEmpty);
  });

  test('failed load throws a load failure', () async {
    controls.failNextLoad = true;

    await expectLater(
      repository.getNotices(),
      throwsA(isA<Failure>().having((f) => f.kind, 'kind', FailureKind.load)),
    );
  });

  test('refresh preserves locally saved read flags', () async {
    await repository.markNoticeAsRead('n_001');

    final refreshed = await repository.refreshNotices();

    expect(byId(refreshed, 'n_001').isRead, isTrue);
  });

  test('empty dataset is surfaced as an empty list', () async {
    controls.returnEmptyNotices = true;

    final notices = await repository.getNotices();

    expect(notices, isEmpty);
  });
}
