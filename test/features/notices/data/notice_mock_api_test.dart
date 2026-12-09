import 'package:campus_ping/core/network/mock_api_handler.dart';
import 'package:campus_ping/features/notices/data/datasources/mock_api_controls.dart';
import 'package:campus_ping/features/notices/data/datasources/notice_mock_api.dart';
import 'package:flutter_test/flutter_test.dart';

const String _seedJson = '''
{
  "server_time": "2026-12-09T10:00:00Z",
  "notices": [
    {"id":"n_001","category":"classes","title_en":"A","title_bn":"ক","body_en":"A","body_bn":"ক","published_at":"09:45:00","is_read":false},
    {"id":"n_002","category":"general","title_en":"B","title_bn":"খ","body_en":"B","body_bn":"খ","published_at":"11:00:00","is_read":true},
    {"id":"n_003","category":"exams","title_en":"C","title_bn":"গ","body_en":"C","body_bn":"গ","published_at":"16:00:01","is_read":false}
  ]
}
''';

NoticeMockApi buildApi(MockApiControls controls, {bool fail = false}) {
  return NoticeMockApi(
    () async => _seedJson,
    controls: controls,
    loadDelay: Duration.zero,
    saveDelay: Duration.zero,
  );
}

Future<MockApiResult> getNotices(NoticeMockApi api, {bool unreadOnly = false}) {
  return api.handle(
    method: 'GET',
    path: '/notices',
    query: unreadOnly ? <String, dynamic>{'filter': 'unread'} : const {},
  );
}

void main() {
  test('GET /notices returns the seeded notices with server time', () async {
    final api = buildApi(MockApiControls());
    final result = await getNotices(api);

    expect(result.statusCode, 200);
    final body = result.body! as Map<String, dynamic>;
    expect(body['server_time'], isA<String>());
    expect((body['notices'] as List).length, 3);
  });

  test('GET /notices?filter=unread returns only unread notices', () async {
    final api = buildApi(MockApiControls());
    final result = await getNotices(api, unreadOnly: true);

    final notices = (result.body! as Map<String, dynamic>)['notices'] as List;
    expect(notices.length, 2);
    expect(notices.every((item) => (item as Map)['is_read'] == false), isTrue);
  });

  test('marking a notice read is reflected by the next GET', () async {
    final api = buildApi(MockApiControls());

    final response = await api.handle(
      method: 'POST',
      path: '/notices/n_001/read',
    );
    expect(response.statusCode, 200);
    expect((response.body! as Map)['is_read'], isTrue);

    final unread = await getNotices(api, unreadOnly: true);
    final ids = <String>[
      for (final item in (unread.body! as Map)['notices'] as List)
        (item as Map)['id'] as String,
    ];
    expect(ids, isNot(contains('n_001')));
  });

  test('marking a notice unread is reflected by the next GET', () async {
    final api = buildApi(MockApiControls());

    final response = await api.handle(
      method: 'POST',
      path: '/notices/n_002/unread',
    );
    expect(response.statusCode, 200);
    expect((response.body! as Map)['is_read'], isFalse);

    final unread = await getNotices(api, unreadOnly: true);
    final ids = <String>[
      for (final item in (unread.body! as Map)['notices'] as List)
        (item as Map)['id'] as String,
    ];
    expect(ids, contains('n_002'));
  });

  test('read-all reports how many notices were updated', () async {
    final api = buildApi(MockApiControls());

    final response = await api.handle(
      method: 'POST',
      path: '/notices/read-all',
    );

    expect(response.statusCode, 200);
    expect((response.body! as Map)['updated'], 2);
  });

  test('unknown notice returns 404', () async {
    final api = buildApi(MockApiControls());
    final response = await api.handle(
      method: 'POST',
      path: '/notices/missing/read',
    );

    expect(response.statusCode, 404);
  });

  group('deterministic failure switches', () {
    test('fail next load fails once then resets', () async {
      final controls = MockApiControls()..failNextLoad = true;
      final api = buildApi(controls);

      expect((await getNotices(api)).statusCode, 500);
      expect(controls.failNextLoad, isFalse);
      expect((await getNotices(api)).statusCode, 200);
    });

    test('fail next single save fails once then resets', () async {
      final controls = MockApiControls()..failNextSingleSave = true;
      final api = buildApi(controls);

      final failed = await api.handle(
        method: 'POST',
        path: '/notices/n_001/read',
      );
      expect(failed.statusCode, 500);
      expect(controls.failNextSingleSave, isFalse);

      final ok = await api.handle(method: 'POST', path: '/notices/n_001/read');
      expect(ok.statusCode, 200);
    });

    test('fail next bulk save fails once then resets', () async {
      final controls = MockApiControls()..failNextBulkSave = true;
      final api = buildApi(controls);

      expect(
        (await api.handle(
          method: 'POST',
          path: '/notices/read-all',
        )).statusCode,
        500,
      );
      expect(controls.failNextBulkSave, isFalse);
      expect(
        (await api.handle(
          method: 'POST',
          path: '/notices/read-all',
        )).statusCode,
        200,
      );
    });

    test('return empty dataset hides notices on demand', () async {
      final controls = MockApiControls()..returnEmptyNotices = true;
      final api = buildApi(controls);

      final result = await getNotices(api);
      expect((result.body! as Map)['notices'], isEmpty);
    });
  });
}
