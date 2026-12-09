import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/network/network_status.dart';
import '../../domain/entities/notice.dart';
import '../../domain/repositories/notice_repository.dart';
import '../datasources/notice_local_datasource.dart';
import '../datasources/notice_remote_datasource.dart';
import '../models/notice_model.dart';

class NoticeRepositoryImpl implements NoticeRepository {
  NoticeRepositoryImpl(
    this._remote,
    this._local, {
    this.networkStatus = const AlwaysOnlineNetworkStatus(),
  });

  final NoticeRemoteDataSource _remote;
  final NoticeLocalDataSource _local;
  final NetworkStatus networkStatus;

  @override
  Future<List<Notice>> getNotices() async {
    await _requireConnection(FailureKind.load);
    try {
      final models = await _remote.fetchNotices();
      final flags = _local.readFlags();

      final notices = <Notice>[
        for (final model in models)
          model.toEntity(isRead: flags[model.id] ?? model.isRead),
      ];

      // Newest first. Mock timestamps are zero-padded HH:mm:ss, so a plain
      // string comparison is a valid time ordering.
      notices.sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
      return notices;
    } on AppException catch (error) {
      throw Failure(FailureKind.load, cause: error);
    } catch (error) {
      throw Failure(FailureKind.load, cause: error);
    }
  }

  @override
  Future<List<Notice>> refreshNotices() async {
    try {
      return await getNotices();
    } on Failure catch (failure) {
      throw Failure(FailureKind.refresh, cause: failure.cause);
    }
  }

  @override
  Future<void> markNoticeAsRead(String id) => _setRead(id, isRead: true);

  @override
  Future<void> markNoticeAsUnread(String id) => _setRead(id, isRead: false);

  Future<void> _setRead(String id, {required bool isRead}) async {
    await _requireConnection(
      FailureKind.save,
      noticeId: id,
      targetRead: isRead,
    );
    try {
      // Persist only after the server accepts the change: a failed save must
      // leave the previously stored state untouched.
      await _remote.setNoticeRead(id, isRead: isRead);
      final flags = _local.readFlags()..[id] = isRead;
      await _local.saveReadFlags(flags);
    } on Failure catch (failure) {
      throw Failure(
        FailureKind.save,
        noticeId: id,
        targetRead: isRead,
        cause: failure.cause,
      );
    } on AppException catch (error) {
      throw Failure(
        FailureKind.save,
        noticeId: id,
        targetRead: isRead,
        cause: error,
      );
    } catch (error) {
      throw Failure(
        FailureKind.storage,
        noticeId: id,
        targetRead: isRead,
        cause: error,
      );
    }
  }

  @override
  Future<void> markAllAsRead(List<String> ids) async {
    await _requireConnection(FailureKind.bulkSave);
    try {
      await _remote.markAllAsRead();
      final flags = _local.readFlags();
      for (final id in ids) {
        flags[id] = true;
      }
      await _local.saveReadFlags(flags);
    } on AppException catch (error) {
      throw Failure(FailureKind.bulkSave, cause: error);
    } catch (error) {
      throw Failure(FailureKind.bulkSave, cause: error);
    }
  }

  /// Surfaces an offline device as a typed failure so the UI shows the same
  /// error state (load) or rollback + Retry snackbar (save) as a mock failure.
  Future<void> _requireConnection(
    FailureKind kind, {
    String? noticeId,
    bool? targetRead,
  }) async {
    if (await networkStatus.isOnline) return;
    throw Failure(
      kind,
      noticeId: noticeId,
      targetRead: targetRead,
      cause: const AppException('No internet connection'),
    );
  }
}
