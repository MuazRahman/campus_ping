import '../entities/notice.dart';

/// Domain contract for notice data. Implemented in the data layer.
abstract interface class NoticeRepository {
  /// Fetches all notices and merges locally persisted read flags.
  Future<List<Notice>> getNotices();

  /// Re-fetches notices (pull-to-refresh) while preserving read flags.
  Future<List<Notice>> refreshNotices();

  /// Persists and remotely saves a single read flag.
  Future<void> markNoticeAsRead(String id);

  /// Persists and remotely saves a single unread flag.
  Future<void> markNoticeAsUnread(String id);

  /// Saves read flags for [ids] in one bulk operation.
  Future<void> markAllAsRead(List<String> ids);
}
