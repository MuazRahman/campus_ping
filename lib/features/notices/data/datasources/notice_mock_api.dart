import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/network/mock_api_handler.dart';
import 'mock_api_controls.dart';

/// In-memory fake API. Owns the seeded notices and the read flags for the
/// lifetime of the app, exactly like a tiny server would.
///
/// Delays are configurable and failures are deterministic (see
/// [MockApiControls]). No randomness is involved anywhere.
class NoticeMockApi implements MockApiHandler {
  NoticeMockApi(
    this._loadSeedJson, {
    required this.controls,
    this.loadDelay = AppConstants.mockLoadDelay,
    this.saveDelay = AppConstants.mockSaveDelay,
  });

  final Future<String> Function() _loadSeedJson;
  final MockApiControls controls;
  final Duration loadDelay;
  final Duration saveDelay;

  List<Map<String, dynamic>>? _notices;
  final Set<String> _readIds = <String>{};

  bool get isLoaded => _notices != null;

  /// Read-only view used by tests / debug tooling.
  @visibleForTesting
  Set<String> get readIds => Set<String>.unmodifiable(_readIds);

  Future<void> _ensureLoaded() async {
    if (_notices != null) return;

    final raw = await _loadSeedJson();
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final items = (decoded['notices'] as List?) ?? const <dynamic>[];

    _notices = <Map<String, dynamic>>[
      for (final item in items)
        Map<String, dynamic>.from(item as Map<dynamic, dynamic>),
    ];

    for (final notice in _notices!) {
      if (notice['is_read'] == true) {
        _readIds.add(notice['id'] as String);
      }
    }
  }

  /// Dispatches a fake HTTP request.
  @override
  Future<MockApiResult> handle({
    required String method,
    required String path,
    Map<String, dynamic> query = const <String, dynamic>{},
  }) async {
    await _ensureLoaded();

    if (method == 'GET' && path == '/notices') {
      await _delay(loadDelay);
      if (controls.failNextLoad) {
        controls.failNextLoad = false;
        return _failure();
      }
      final unreadOnly = query['filter']?.toString() == 'unread';
      final notices = controls.returnEmptyNotices
          ? const <Map<String, dynamic>>[]
          : _snapshot(unreadOnly: unreadOnly);
      return MockApiResult(200, <String, dynamic>{
        'server_time': DateTime.now().toUtc().toIso8601String(),
        'notices': notices,
      });
    }

    final singleSave = RegExp(r'^/notices/([^/]+)/(read|unread)$')
        .firstMatch(path);
    if (method == 'POST' && singleSave != null) {
      await _delay(saveDelay);
      if (controls.failNextSingleSave) {
        controls.failNextSingleSave = false;
        return _failure();
      }
      final id = singleSave.group(1)!;
      final isRead = singleSave.group(2) == 'read';
      final exists = _notices!.any((notice) => notice['id'] == id);
      if (!exists) {
        return const MockApiResult(404, <String, dynamic>{
          'message': 'Notice not found',
        });
      }
      if (isRead) {
        _readIds.add(id);
      } else {
        _readIds.remove(id);
      }
      return MockApiResult(200, <String, dynamic>{'id': id, 'is_read': isRead});
    }

    if (method == 'POST' && path == '/notices/read-all') {
      await _delay(saveDelay);
      if (controls.failNextBulkSave) {
        controls.failNextBulkSave = false;
        return _failure();
      }
      final ids = _notices!.map((notice) => notice['id'] as String).toList();
      final updated = ids.where((id) => !_readIds.contains(id)).length;
      _readIds.addAll(ids);
      return MockApiResult(200, <String, dynamic>{'updated': updated});
    }

    return const MockApiResult(404, <String, dynamic>{'message': 'Not found'});
  }

  List<Map<String, dynamic>> _snapshot({required bool unreadOnly}) {
    return <Map<String, dynamic>>[
      for (final notice in _notices!)
        if (!unreadOnly || !_readIds.contains(notice['id']))
          <String, dynamic>{
            ...notice,
            'is_read': _readIds.contains(notice['id']),
          },
    ];
  }

  Future<void> _delay(Duration duration) async {
    if (duration > Duration.zero) {
      await Future<void>.delayed(duration);
    }
  }

  MockApiResult _failure() => const MockApiResult(500, <String, dynamic>{
    'message': 'Simulated server failure',
  });
}
