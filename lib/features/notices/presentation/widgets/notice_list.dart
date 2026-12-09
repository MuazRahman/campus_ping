import 'package:flutter/material.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../domain/entities/notice.dart';
import 'notice_card.dart';
import 'swipeable_notice.dart';

/// Vertically scrollable list of notice cards, newest first.
class NoticeList extends StatelessWidget {
  const NoticeList({
    required this.notices,
    required this.expandedNoticeId,
    required this.onNoticeTap,
    required this.onSwipe,
    super.key,
  });

  final List<Notice> notices;
  final String? expandedNoticeId;
  final ValueChanged<String> onNoticeTap;
  final Future<void> Function(String id, bool isRead) onSwipe;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.section,
      ),
      itemCount: notices.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.cardGap),
      itemBuilder: (context, index) {
        final notice = notices[index];
        return SwipeableNotice(
          key: ValueKey<String>(notice.id),
          notice: notice,
          onSwipe: (isRead) => onSwipe(notice.id, isRead),
          child: NoticeCard(
            notice: notice,
            isExpanded: expandedNoticeId == notice.id,
            onTap: () => onNoticeTap(notice.id),
          ),
        );
      },
    );
  }
}
