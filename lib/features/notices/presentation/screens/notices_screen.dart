import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../providers/notice_provider.dart';
import '../states/notice_state.dart';
import '../widgets/debug_mock_panel.dart';
import '../widgets/notice_empty_state.dart';
import '../widgets/notice_error_state.dart';
import '../widgets/notice_filter_chips.dart';
import '../widgets/notice_list.dart';
import '../widgets/notice_skeleton.dart';
import '../widgets/notices_header.dart';

/// The single screen of the application.
class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // `.tr()` reads a global string table, so widgets that only call it do not
    // rebuild by themselves. Depending on the active locale here refreshes the
    // whole screen (filter chips, cards, empty states) immediately when the
    // header menu switches language.
    final _ = context.locale;

    final state = ref.watch(noticeProvider);
    final controller = ref.read(noticeProvider.notifier);

    ref.listen<NoticeState>(noticeProvider, (previous, next) {
      final failure = next.failure;
      if (failure == null || identical(previous?.failure, failure)) return;
      // Load failures are communicated by the full error state.
      if (failure.kind == FailureKind.load) return;

      AppSnackbar.showSaveFailure(
        context,
        isRefresh: failure.kind == FailureKind.refresh,
        isUnread: failure.targetRead == false,
        onRetry: controller.retry,
      );
    });

    Future<void> handleSwipe(String id, bool isRead) async {
      final applied = await controller.setReadFromSwipe(id, isRead);
      if (!applied || !context.mounted) return;
      AppSnackbar.showReadStatus(
        context,
        isRead: isRead,
        onUndo: () => controller.undoSwipe(id, isRead),
      );
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            NoticesHeader(
              unreadCount: state.unreadCount,
              isBusy: state.bulkSaveInProgress,
              onMarkAllRead: controller.markAllAsRead,
              onDebugLongPress: kDebugMode
                  ? () => showMockDebugPanel(context, ref)
                  : null,
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: NoticeFilterChips(
                selected: state.filter,
                unreadCount: state.unreadCount,
                onSelected: controller.selectFilter,
              ),
            ),
            Expanded(
              child: _NoticesBody(
                state: state,
                controller: controller,
                onSwipe: handleSwipe,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoticesBody extends StatelessWidget {
  const _NoticesBody({
    required this.state,
    required this.controller,
    required this.onSwipe,
  });

  final NoticeState state;
  final NoticeNotifier controller;
  final Future<void> Function(String id, bool isRead) onSwipe;

  @override
  Widget build(BuildContext context) {
    switch (state.status) {
      case NoticeStatus.initial:
      case NoticeStatus.loading:
        return const NoticeSkeleton();
      case NoticeStatus.error:
        return NoticeErrorState(onRetry: controller.load);
      case NoticeStatus.loaded:
        if (state.notices.isEmpty) {
          return RefreshIndicator(
            onRefresh: controller.refresh,
            child: const NoticeEmptyState.general(),
          );
        }
        if (state.isUnreadEmpty) {
          return RefreshIndicator(
            onRefresh: controller.refresh,
            child: const NoticeEmptyState.caughtUp(),
          );
        }
        if (state.visibleNotices.isEmpty) {
          return RefreshIndicator(
            onRefresh: controller.refresh,
            child: const NoticeEmptyState.general(),
          );
        }
        return RefreshIndicator(
          onRefresh: controller.refresh,
          child: NoticeList(
            notices: state.visibleNotices,
            expandedNoticeId: state.expandedNoticeId,
            onNoticeTap: controller.toggleExpanded,
            onSwipe: onSwipe,
          ),
        );
    }
  }
}
