import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/errors/failure.dart';
import '../../domain/entities/notice.dart';

part 'notice_state.freezed.dart';

enum NoticeStatus { initial, loading, loaded, error }

/// Filters shown as chips. `all` and `unread` are mandatory; the category
/// filters are the bonus from the brief.
enum NoticeFilter { all, unread, classes, exams, general }

@freezed
abstract class NoticeState with _$NoticeState {
  const factory NoticeState({
    @Default(NoticeStatus.initial) NoticeStatus status,
    @Default(<Notice>[]) List<Notice> notices,
    @Default(NoticeFilter.all) NoticeFilter filter,
    String? expandedNoticeId,
    @Default(<String>{}) Set<String> pendingSaveIds,
    @Default(false) bool bulkSaveInProgress,
    @Default(false) bool isRefreshing,
    Failure? failure,
  }) = _NoticeState;

  const NoticeState._();

  int get unreadCount => notices.where((notice) => notice.isUnread).length;

  bool get canMarkAllRead => unreadCount > 0 && !bulkSaveInProgress;

  bool get isGeneralEmpty => status == NoticeStatus.loaded && notices.isEmpty;

  bool get isUnreadEmpty =>
      status == NoticeStatus.loaded &&
      notices.isNotEmpty &&
      filter == NoticeFilter.unread &&
      unreadCount == 0;

  /// The list currently rendered for the selected filter.
  List<Notice> get visibleNotices {
    switch (filter) {
      case NoticeFilter.all:
        return notices;
      case NoticeFilter.unread:
        return notices.where((notice) => notice.isUnread).toList();
      case NoticeFilter.classes:
        return notices.where((notice) => notice.category == 'classes').toList();
      case NoticeFilter.exams:
        return notices.where((notice) => notice.category == 'exams').toList();
      case NoticeFilter.general:
        return notices.where((notice) => notice.category == 'general').toList();
    }
  }
}
