import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/errors/failure.dart';
import '../../di/providers.dart';
import '../../domain/entities/notice.dart';
import '../states/notice_state.dart';

part 'notice_provider.g.dart';

/// Main notice controller.
///
/// Owns fetching, filtering, expansion, optimistic read updates, rollback,
/// retry and concurrency protection. Widgets only call these methods.
@riverpod
class NoticeNotifier extends _$NoticeNotifier {
  /// Incremented whenever a bulk operation starts, so single-save failures
  /// that predate a newer bulk success cannot roll it back.
  int _bulkEpoch = 0;

  /// Per-notice operation epochs; only the latest operation may roll back.
  final Map<String, int> _saveEpochs = <String, int>{};

  @override
  NoticeState build() {
    Future<void>.microtask(load);
    return const NoticeState();
  }

  Future<void> load() async {
    state = state.copyWith(status: NoticeStatus.loading, failure: null);
    try {
      final notices = await ref.read(noticeUseCasesProvider).getNotices();
      if (!ref.mounted) return;
      state = state.copyWith(
        status: NoticeStatus.loaded,
        notices: notices,
        failure: null,
      );
    } on Failure catch (failure) {
      if (!ref.mounted) return;
      state = state.copyWith(
        status: NoticeStatus.error,
        failure: Failure(FailureKind.load, cause: failure.cause),
      );
    } catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(
        status: NoticeStatus.error,
        failure: Failure(FailureKind.load, cause: error),
      );
    }
  }

  Future<void> refresh() async {
    if (state.isRefreshing) return;
    // The brief lists refresh-in-progress as a loading state, so the skeleton
    // replaces the list for the duration of the request. The fetched notices are
    // kept in state (not cleared), which lets a failed refresh fall back to the
    // existing list instead of an error screen.
    state = state.copyWith(
      status: NoticeStatus.loading,
      isRefreshing: true,
      failure: null,
    );
    try {
      final notices = await ref.read(noticeUseCasesProvider).refreshNotices();
      if (!ref.mounted) return;
      state = state.copyWith(
        status: NoticeStatus.loaded,
        notices: notices,
        isRefreshing: false,
        failure: null,
      );
    } on Failure catch (failure) {
      if (!ref.mounted) return;
      final hasContent = state.notices.isNotEmpty;
      state = state.copyWith(
        status: hasContent ? NoticeStatus.loaded : NoticeStatus.error,
        isRefreshing: false,
        failure: Failure(
          hasContent ? FailureKind.refresh : FailureKind.load,
          cause: failure.cause,
        ),
      );
    } catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(
        isRefreshing: false,
        failure: Failure(FailureKind.refresh, cause: error),
      );
    }
  }

  void selectFilter(NoticeFilter filter) {
    state = state.copyWith(filter: filter);
  }

  /// Expands a card in place and optimistically marks it read.
  ///
  /// Opening an already-read notice only toggles expansion.
  void toggleExpanded(String id) {
    if (state.expandedNoticeId == id) {
      state = state.copyWith(expandedNoticeId: null);
      return;
    }

    final notice = _findNotice(id);
    state = state.copyWith(expandedNoticeId: id);

    if (notice != null &&
        notice.isUnread &&
        !state.pendingSaveIds.contains(id)) {
      unawaited(_setRead(id, true));
    }
  }

  /// Applies a directional swipe (right = read, left = unread).
  ///
  /// Returns `true` only when the state actually changed and the mock save
  /// succeeded, so the UI knows whether to offer Undo. Repeated swipes during
  /// an in-flight save and no-op directions are ignored.
  Future<bool> setReadFromSwipe(String id, bool isRead) async {
    if (state.bulkSaveInProgress || state.pendingSaveIds.contains(id)) {
      return false;
    }
    final notice = _findNotice(id);
    if (notice == null || notice.isRead == isRead) return false;
    return _setRead(id, isRead);
  }

  /// Reverts a successful swipe, but only while the notice still shows the
  /// state that swipe produced.
  Future<void> undoSwipe(String id, bool appliedRead) async {
    final notice = _findNotice(id);
    if (notice == null || notice.isRead != appliedRead) return;
    await setReadFromSwipe(id, !appliedRead);
  }

  /// Optimistically marks every unread notice as read, with full rollback.
  Future<void> markAllAsRead() async {
    if (state.bulkSaveInProgress || state.unreadCount == 0) return;

    final snapshot = List<Notice>.of(state.notices);
    final ids = <String>[
      for (final notice in snapshot)
        if (notice.isUnread) notice.id,
    ];
    final epoch = ++_bulkEpoch;

    state = state.copyWith(
      notices: <Notice>[
        for (final notice in snapshot) notice.copyWith(isRead: true),
      ],
      bulkSaveInProgress: true,
      failure: null,
    );

    try {
      await ref.read(noticeUseCasesProvider).markAllAsRead(ids);
    } on Failure catch (failure) {
      if (!ref.mounted || _bulkEpoch != epoch) return;
      state = state.copyWith(
        notices: snapshot,
        failure: Failure(FailureKind.bulkSave, cause: failure.cause),
      );
    } catch (error) {
      if (!ref.mounted || _bulkEpoch != epoch) return;
      state = state.copyWith(
        notices: snapshot,
        failure: Failure(FailureKind.bulkSave, cause: error),
      );
    } finally {
      if (ref.mounted && _bulkEpoch == epoch) {
        state = state.copyWith(bulkSaveInProgress: false);
      }
    }
  }

  /// Re-runs the operation that produced the current failure.
  Future<void> retry() async {
    final failure = state.failure;
    if (failure == null) return;

    state = state.copyWith(failure: null);

    switch (failure.kind) {
      case FailureKind.save:
        final id = failure.noticeId;
        if (id != null) {
          await _setRead(id, failure.targetRead ?? true);
        } else {
          await load();
        }
      case FailureKind.bulkSave:
        await markAllAsRead();
      case FailureKind.load:
      case FailureKind.refresh:
      case FailureKind.storage:
      case FailureKind.unknown:
        await load();
    }
  }

  void dismissFailure() {
    if (state.failure == null) return;
    state = state.copyWith(failure: null);
  }

  Future<bool> _setRead(String id, bool isRead) async {
    final notice = _findNotice(id);
    if (notice == null || notice.isRead == isRead) return false;

    final previousRead = notice.isRead;
    final epoch = (_saveEpochs[id] ?? 0) + 1;
    _saveEpochs[id] = epoch;
    final bulkEpochAtStart = _bulkEpoch;

    state = state.copyWith(
      notices: _withRead(id, isRead),
      pendingSaveIds: <String>{...state.pendingSaveIds, id},
      failure: null,
    );

    try {
      final useCases = ref.read(noticeUseCasesProvider);
      if (isRead) {
        await useCases.markNoticeAsRead(id);
      } else {
        await useCases.markNoticeAsUnread(id);
      }
      return ref.mounted && _saveEpochs[id] == epoch;
    } on Failure catch (failure) {
      _rollbackIfLatest(
        id,
        epoch,
        bulkEpochAtStart,
        previousRead,
        isRead,
        failure.cause,
      );
      return false;
    } catch (error) {
      _rollbackIfLatest(
        id,
        epoch,
        bulkEpochAtStart,
        previousRead,
        isRead,
        error,
      );
      return false;
    } finally {
      if (ref.mounted && _saveEpochs[id] == epoch) {
        state = state.copyWith(
          pendingSaveIds: <String>{...state.pendingSaveIds}..remove(id),
        );
      }
    }
  }

  void _rollbackIfLatest(
    String id,
    int epoch,
    int bulkEpochAtStart,
    bool previousRead,
    bool targetRead,
    Object? cause,
  ) {
    if (!ref.mounted) return;
    final noNewerSingleSave = _saveEpochs[id] == epoch;
    final noNewerBulkSave = _bulkEpoch == bulkEpochAtStart;
    if (!noNewerSingleSave || !noNewerBulkSave) return;

    state = state.copyWith(
      notices: _withRead(id, previousRead),
      failure: Failure(
        FailureKind.save,
        noticeId: id,
        targetRead: targetRead,
        cause: cause,
      ),
    );
  }

  List<Notice> _withRead(String id, bool isRead) {
    return <Notice>[
      for (final notice in state.notices)
        if (notice.id == id) notice.copyWith(isRead: isRead) else notice,
    ];
  }

  Notice? _findNotice(String id) {
    for (final notice in state.notices) {
      if (notice.id == id) return notice;
    }
    return null;
  }
}
