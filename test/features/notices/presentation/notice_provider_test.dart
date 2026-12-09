import 'dart:async';

import 'package:campus_ping/core/errors/failure.dart';
import 'package:campus_ping/features/notices/di/providers.dart';
import 'package:campus_ping/features/notices/domain/entities/notice.dart';
import 'package:campus_ping/features/notices/presentation/providers/notice_provider.dart';
import 'package:campus_ping/features/notices/presentation/states/notice_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/test_notices.dart';

/// Repository whose single save can be completed manually, to test ordering.
class ControlledRepository extends FakeNoticeRepository {
  final Completer<void> singleSave = Completer<void>();

  @override
  Future<void> markNoticeAsRead(String id) async {
    saveCalls++;
    savedIds.add(id);
    await singleSave.future;
    throw Failure(FailureKind.save, noticeId: id);
  }
}

void main() {
  late FakeNoticeRepository repository;
  late ProviderContainer container;

  Notice byId(String id) =>
      container.read(noticeProvider).notices.firstWhere((n) => n.id == id);

  Future<void> start() async {
    container = ProviderContainer.test(
      overrides: <Object>[
        noticeRepositoryProvider.overrideWithValue(repository),
      ].cast(),
    );
    // Keep the auto-dispose provider alive for the whole test.
    container.listen(noticeProvider, (_, _) {});
    await pumpEventQueue();
  }

  setUp(() {
    repository = FakeNoticeRepository();
  });

  test('loads notices and derives the unread count', () async {
    await start();

    final state = container.read(noticeProvider);
    expect(state.status, NoticeStatus.loaded);
    expect(state.notices.length, 3);
    expect(state.unreadCount, 2);
    expect(state.canMarkAllRead, isTrue);
    expect(repository.loadCalls, 1);
  });

  test('opening an unread notice marks it read immediately', () async {
    repository.saveDelay = const Duration(milliseconds: 20);
    await start();

    final notifier = container.read(noticeProvider.notifier);
    notifier.toggleExpanded('n_001');

    final optimistic = container.read(noticeProvider);
    expect(optimistic.expandedNoticeId, 'n_001');
    expect(byId('n_001').isRead, isTrue);
    expect(optimistic.unreadCount, 1);
    expect(optimistic.pendingSaveIds, contains('n_001'));

    await Future<void>.delayed(const Duration(milliseconds: 40));

    expect(byId('n_001').isRead, isTrue);
    expect(container.read(noticeProvider).pendingSaveIds, isEmpty);
    expect(container.read(noticeProvider).failure, isNull);
  });

  test('opening a read notice never triggers a save', () async {
    await start();

    container.read(noticeProvider.notifier).toggleExpanded('n_002');

    expect(repository.saveCalls, 0);
    expect(container.read(noticeProvider).expandedNoticeId, 'n_002');
  });

  test('tapping the expanded notice collapses it', () async {
    await start();
    final notifier = container.read(noticeProvider.notifier);

    notifier.toggleExpanded('n_002');
    notifier.toggleExpanded('n_002');

    expect(container.read(noticeProvider).expandedNoticeId, isNull);
  });

  test('failed save rolls the notice back and exposes the failure', () async {
    repository.failSaveIds.add('n_001');
    await start();

    container.read(noticeProvider.notifier).toggleExpanded('n_001');
    await pumpEventQueue();

    final state = container.read(noticeProvider);
    expect(byId('n_001').isRead, isFalse);
    expect(state.unreadCount, 2);
    expect(state.failure?.kind, FailureKind.save);
    expect(state.failure?.noticeId, 'n_001');
    expect(state.failure?.targetRead, isTrue);
    expect(state.pendingSaveIds, isEmpty);
  });

  test('swiping right marks an unread notice read', () async {
    await start();
    final notifier = container.read(noticeProvider.notifier);

    final applied = await notifier.setReadFromSwipe('n_001', true);

    expect(applied, isTrue);
    expect(byId('n_001').isRead, isTrue);
    expect(container.read(noticeProvider).unreadCount, 1);
    expect(repository.saveCalls, 1);
    expect(repository.savedIds, <String>['n_001']);
  });

  test('swiping left marks a read notice unread', () async {
    await start();
    final notifier = container.read(noticeProvider.notifier);

    final applied = await notifier.setReadFromSwipe('n_002', false);

    expect(applied, isTrue);
    expect(byId('n_002').isRead, isFalse);
    expect(container.read(noticeProvider).unreadCount, 3);
    expect(repository.unreadCalls, 1);
    expect(repository.savedUnreadIds, <String>['n_002']);
  });

  test('swiping in a no-op direction saves nothing', () async {
    await start();
    final notifier = container.read(noticeProvider.notifier);

    expect(await notifier.setReadFromSwipe('n_001', true), isTrue);
    expect(await notifier.setReadFromSwipe('n_001', true), isFalse);
    expect(await notifier.setReadFromSwipe('n_002', false), isTrue);
    expect(await notifier.setReadFromSwipe('n_002', false), isFalse);

    expect(repository.saveCalls, 1);
    expect(repository.unreadCalls, 1);
  });

  test('failed unread save rolls back and retry applies the target', () async {
    repository.failUnreadSaveIds.add('n_002');
    await start();
    final notifier = container.read(noticeProvider.notifier);

    final applied = await notifier.setReadFromSwipe('n_002', false);

    expect(applied, isFalse);
    expect(byId('n_002').isRead, isTrue);
    final failed = container.read(noticeProvider);
    expect(failed.failure?.kind, FailureKind.save);
    expect(failed.failure?.targetRead, isFalse);
    expect(failed.pendingSaveIds, isEmpty);

    repository.failUnreadSaveIds.clear();
    await notifier.retry();
    await pumpEventQueue();

    expect(byId('n_002').isRead, isFalse);
    expect(container.read(noticeProvider).failure, isNull);
    expect(repository.unreadCalls, 2);
  });

  test('undo reverts a successful swipe', () async {
    await start();
    final notifier = container.read(noticeProvider.notifier);

    expect(await notifier.setReadFromSwipe('n_001', true), isTrue);
    await notifier.undoSwipe('n_001', true);

    expect(byId('n_001').isRead, isFalse);
    expect(repository.savedIds, <String>['n_001']);
    expect(repository.savedUnreadIds, <String>['n_001']);
  });

  test('swipe is ignored while the notice has a save in flight', () async {
    final controlled = ControlledRepository();
    repository = controlled;
    container = ProviderContainer.test(
      overrides: <Object>[
        noticeRepositoryProvider.overrideWithValue(controlled),
      ].cast(),
    );
    container.listen(noticeProvider, (_, _) {});
    await pumpEventQueue();

    final notifier = container.read(noticeProvider.notifier);
    final first = notifier.setReadFromSwipe('n_001', true);
    await pumpEventQueue();

    expect(await notifier.setReadFromSwipe('n_001', false), isFalse);

    controlled.singleSave.completeError(
      const Failure(FailureKind.save, noticeId: 'n_001', targetRead: true),
    );
    expect(await first, isFalse);
  });

  test('retry after a failed save marks the notice read', () async {
    repository.failSaveIds.add('n_001');
    await start();

    final notifier = container.read(noticeProvider.notifier);
    notifier.toggleExpanded('n_001');
    await pumpEventQueue();
    expect(byId('n_001').isRead, isFalse);

    repository.failSaveIds.clear();
    await notifier.retry();
    await pumpEventQueue();

    expect(byId('n_001').isRead, isTrue);
    expect(container.read(noticeProvider).failure, isNull);
  });

  test('mark all read succeeds and clears every unread notice', () async {
    await start();

    await container.read(noticeProvider.notifier).markAllAsRead();

    final state = container.read(noticeProvider);
    expect(state.unreadCount, 0);
    expect(state.notices.every((notice) => notice.isRead), isTrue);
    expect(state.bulkSaveInProgress, isFalse);
    expect(repository.bulkCalls, 1);
  });

  test('failed bulk save restores the whole snapshot', () async {
    repository.failBulk = true;
    await start();

    await container.read(noticeProvider.notifier).markAllAsRead();

    final state = container.read(noticeProvider);
    expect(state.unreadCount, 2);
    expect(byId('n_001').isRead, isFalse);
    expect(byId('n_003').isRead, isFalse);
    expect(state.failure?.kind, FailureKind.bulkSave);
    expect(state.bulkSaveInProgress, isFalse);
  });

  test('retry after a failed bulk save marks everything read', () async {
    repository.failBulk = true;
    await start();

    final notifier = container.read(noticeProvider.notifier);
    await notifier.markAllAsRead();
    expect(container.read(noticeProvider).failure?.kind, FailureKind.bulkSave);
    expect(container.read(noticeProvider).unreadCount, 2);

    repository.failBulk = false;
    await notifier.retry();
    await pumpEventQueue();

    final state = container.read(noticeProvider);
    expect(state.unreadCount, 0);
    expect(state.failure, isNull);
    expect(repository.bulkCalls, 2);
  });

  test('repeated taps during an in-flight save create one request', () async {
    repository.saveDelay = const Duration(milliseconds: 50);
    await start();

    final notifier = container.read(noticeProvider.notifier);
    notifier.toggleExpanded('n_001'); // expand + save
    notifier.toggleExpanded('n_001'); // collapse
    notifier.toggleExpanded('n_001'); // expand again (already pending)

    expect(repository.saveCalls, 1);
    await Future<void>.delayed(const Duration(milliseconds: 80));
  });

  test('mark all read is ignored while a bulk save is running', () async {
    repository.bulkDelay = const Duration(milliseconds: 30);
    await start();

    final notifier = container.read(noticeProvider.notifier);
    final first = notifier.markAllAsRead();
    await pumpEventQueue();
    await notifier.markAllAsRead(); // guarded

    await first;
    expect(repository.bulkCalls, 1);
  });

  test('stale single-save failure cannot undo a newer bulk success', () async {
    final controlled = ControlledRepository();
    repository = controlled;
    container = ProviderContainer.test(
      overrides: <Object>[
        noticeRepositoryProvider.overrideWithValue(controlled),
      ].cast(),
    );
    container.listen(noticeProvider, (_, _) {});
    await pumpEventQueue();

    final notifier = container.read(noticeProvider.notifier);
    notifier.toggleExpanded('n_001'); // single save hangs
    await pumpEventQueue();

    await notifier.markAllAsRead(); // newer bulk succeeds
    expect(container.read(noticeProvider).unreadCount, 0);

    controlled.singleSave.completeError(
      const Failure(FailureKind.save, noticeId: 'n_001'),
    );
    await pumpEventQueue();

    final state = container.read(noticeProvider);
    expect(state.notices.every((notice) => notice.isRead), isTrue);
    expect(state.failure, isNull);
  });

  test('load failure shows the error status and retry recovers', () async {
    repository.failLoad = true;
    await start();

    expect(container.read(noticeProvider).status, NoticeStatus.error);

    repository.failLoad = false;
    await container.read(noticeProvider.notifier).retry();
    await pumpEventQueue();

    final state = container.read(noticeProvider);
    expect(state.status, NoticeStatus.loaded);
    expect(state.notices.length, 3);
  });

  test(
    'refresh failure keeps the current list and reports the failure',
    () async {
      await start();
      repository.failLoad = true;

      await container.read(noticeProvider.notifier).refresh();

      final state = container.read(noticeProvider);
      expect(state.status, NoticeStatus.loaded);
      expect(state.notices.length, 3);
      expect(state.failure?.kind, FailureKind.refresh);
      expect(state.isRefreshing, isFalse);
    },
  );

  test('refresh shows the loading state until the request completes', () async {
    await start();
    repository.refreshDelay = const Duration(milliseconds: 50);

    final future = container.read(noticeProvider.notifier).refresh();

    final loading = container.read(noticeProvider);
    expect(loading.status, NoticeStatus.loading);
    expect(loading.isRefreshing, isTrue);
    // Notices are retained so a failed refresh can fall back to them.
    expect(loading.notices.length, 3);

    await future;

    final loaded = container.read(noticeProvider);
    expect(loaded.status, NoticeStatus.loaded);
    expect(loaded.isRefreshing, isFalse);
  });

  test('filters restrict visible notices', () async {
    await start();
    final notifier = container.read(noticeProvider.notifier);

    notifier.selectFilter(NoticeFilter.unread);
    expect(container.read(noticeProvider).visibleNotices.length, 2);

    notifier.selectFilter(NoticeFilter.exams);
    final visible = container.read(noticeProvider).visibleNotices;
    expect(visible.length, 1);
    expect(visible.single.id, 'n_003');

    notifier.selectFilter(NoticeFilter.all);
    expect(container.read(noticeProvider).visibleNotices.length, 3);
  });

  test('dismissing a failure clears it', () async {
    repository.failSaveIds.add('n_001');
    await start();

    final notifier = container.read(noticeProvider.notifier);
    notifier.toggleExpanded('n_001');
    await pumpEventQueue();
    expect(container.read(noticeProvider).failure, isNotNull);

    notifier.dismissFailure();
    expect(container.read(noticeProvider).failure, isNull);
  });
}
