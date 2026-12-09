import '../entities/notice.dart';
import '../repositories/notice_repository.dart';

/// Fetch all notices.
class GetNotices {
  const GetNotices(this._repository);

  final NoticeRepository _repository;

  Future<List<Notice>> call() => _repository.getNotices();
}

/// Refresh notices (pull-to-refresh).
class RefreshNotices {
  const RefreshNotices(this._repository);

  final NoticeRepository _repository;

  Future<List<Notice>> call() => _repository.refreshNotices();
}

/// Mark one notice as read.
class MarkNoticeAsRead {
  const MarkNoticeAsRead(this._repository);

  final NoticeRepository _repository;

  Future<void> call(String id) => _repository.markNoticeAsRead(id);
}

/// Mark one notice as unread.
class MarkNoticeAsUnread {
  const MarkNoticeAsUnread(this._repository);

  final NoticeRepository _repository;

  Future<void> call(String id) => _repository.markNoticeAsUnread(id);
}

/// Mark every given notice as read in a single bulk operation.
class MarkAllAsRead {
  const MarkAllAsRead(this._repository);

  final NoticeRepository _repository;

  Future<void> call(List<String> ids) => _repository.markAllAsRead(ids);
}

/// Small aggregate so the controller receives one dependency.
class NoticeUseCases {
  NoticeUseCases(NoticeRepository repository)
    : getNotices = GetNotices(repository),
      refreshNotices = RefreshNotices(repository),
      markNoticeAsRead = MarkNoticeAsRead(repository),
      markNoticeAsUnread = MarkNoticeAsUnread(repository),
      markAllAsRead = MarkAllAsRead(repository);

  final GetNotices getNotices;
  final RefreshNotices refreshNotices;
  final MarkNoticeAsRead markNoticeAsRead;
  final MarkNoticeAsUnread markNoticeAsUnread;
  final MarkAllAsRead markAllAsRead;
}
