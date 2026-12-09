import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../app/localization/l10n_extensions.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/date_time_formatter.dart';
import '../../domain/entities/notice.dart';
import 'expanded_notice_content.dart';

/// A single notice card. Expands in place - there is no detail screen.
class NoticeCard extends StatelessWidget {
  const NoticeCard({
    required this.notice,
    required this.isExpanded,
    required this.onTap,
    super.key,
  });

  final Notice notice;
  final bool isExpanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final languageCode = context.locale.languageCode;
    final isUnread = notice.isUnread;
    final title = notice.titleFor(languageCode);
    final timeLabel = DateTimeFormatter.relativeTime(notice.publishedAt)
        .trLabel(languageCode);
    final metadata = '$timeLabel · ${notice.category.trCategory()}';

    return Semantics(
      button: true,
      expanded: isExpanded,
      label: (isUnread ? 'a11y_notice_unread' : 'a11y_notice_read').tr(
        namedArgs: <String, String>{'title': title},
      ),
      child: Material(
        color: isUnread ? colors.unreadSurface : colors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
          side: BorderSide(
            color: isUnread
                ? colors.primary.withValues(alpha: 0.35)
                : colors.outline,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    _CategoryIconTile(
                      category: notice.category,
                      emphasized: isUnread,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style:
                                (isUnread
                                        ? textTheme.titleMedium
                                        : textTheme.titleSmall)
                                    ?.copyWith(
                                      color: isUnread
                                          ? colors.textPrimary
                                          : colors.textSecondary,
                                    ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            metadata,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    if (isUnread) ...<Widget>[
                      const SizedBox(width: AppSpacing.sm),
                      const _NewBadge(),
                    ],
                  ],
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.topCenter,
                  child: isExpanded
                      ? ExpandedNoticeContent(notice: notice)
                      : const SizedBox(width: double.infinity),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NewBadge extends StatelessWidget {
  const _NewBadge();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: colors.primary,
        borderRadius: BorderRadius.circular(AppSpacing.badgeRadius),
      ),
      child: Text(
        'new'.tr(),
        style: textTheme.labelSmall?.copyWith(color: colors.onPrimary),
      ),
    );
  }
}

class _CategoryIconTile extends StatelessWidget {
  const _CategoryIconTile({required this.category, required this.emphasized});

  final String category;
  final bool emphasized;

  IconData get _icon {
    switch (category) {
      case 'exams':
        return Icons.assignment_outlined;
      case 'classes':
        return Icons.school_outlined;
      case 'general':
      default:
        return Icons.campaign_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      width: AppSpacing.iconTile,
      height: AppSpacing.iconTile,
      decoration: BoxDecoration(
        color: colors.unreadSurface,
        borderRadius: BorderRadius.circular(AppSpacing.iconTileRadius),
      ),
      child: Icon(
        _icon,
        size: AppSpacing.iconSize,
        color: emphasized ? colors.primary : colors.textSecondary,
      ),
    );
  }
}
