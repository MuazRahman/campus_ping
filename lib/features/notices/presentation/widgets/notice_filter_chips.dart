import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../app/localization/l10n_extensions.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../states/notice_state.dart';

/// Wrapping filter pills: All, Unread (with count) and category filters.
class NoticeFilterChips extends StatelessWidget {
  const NoticeFilterChips({
    required this.selected,
    required this.unreadCount,
    required this.onSelected,
    super.key,
  });

  final NoticeFilter selected;
  final int unreadCount;
  final ValueChanged<NoticeFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final unreadLabel = unreadCount > 0
        ? 'unread_with_count'.tr(
            namedArgs: <String, String>{'count': '$unreadCount'},
          )
        : 'unread'.tr();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: <Widget>[
          _FilterPill(
            label: 'all'.tr(),
            selected: selected == NoticeFilter.all,
            onTap: () => onSelected(NoticeFilter.all),
          ),
          _FilterPill(
            label: unreadLabel,
            selected: selected == NoticeFilter.unread,
            onTap: () => onSelected(NoticeFilter.unread),
          ),
          for (final filter in <NoticeFilter>[
            NoticeFilter.classes,
            NoticeFilter.exams,
            NoticeFilter.general,
          ])
            _FilterPill(
              label: filter.name.trCategory(),
              selected: selected == filter,
              onTap: () => onSelected(filter),
            ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? colors.primary : colors.card,
        shape: StadiumBorder(
          side: BorderSide(color: selected ? colors.primary : colors.outline),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            height: AppSpacing.chipHeight,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            // `widthFactor` keeps each pill intrinsic-width inside the Wrap;
            // a plain Container with `alignment` would stretch full width.
            child: Center(
              widthFactor: 1,
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.labelMedium?.copyWith(
                  color: selected ? colors.onPrimary : colors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
