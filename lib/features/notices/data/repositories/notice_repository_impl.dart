import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/entities/notice.dart';
import '../../domain/repositories/notice_repository.dart';
import '../datasources/notice_local_datasource.dart';
import '../datasources/notice_remote_datasource.dart';
import '../models/notice_model.dart';

class NoticeRepositoryImpl implements NoticeRepository {
  NoticeRepositoryImpl(this._remote, this._local);

  final NoticeRemoteDataSource _remote;
  final NoticeLocalDataSource _local;

  @override
  Future<List<Notice>> getNotices() async {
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
}
