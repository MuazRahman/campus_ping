import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';

/// General empty state and the "all caught up" unread empty state.
///
/// Rendered inside a scrollable so pull-to-refresh keeps working even when
/// there is nothing to display (e.g. after the debug "empty dataset" switch).
class NoticeEmptyState extends StatelessWidget {
  const NoticeEmptyState.general({super.key})
    : _icon = Icons.campaign_outlined,
      _headingKey = 'no_notices',
      _descriptionKey = 'no_notices_description';

  const NoticeEmptyState.caughtUp({super.key})
    : _icon = Icons.done_all_rounded,
      _headingKey = 'all_caught_up',
      _descriptionKey = 'all_caught_up_description';

  final IconData _icon;
  final String _headingKey;
  final String _descriptionKey;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: <Widget>[
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.section),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Container(
                    width: AppSpacing.emptyIconCircle,
                    height: AppSpacing.emptyIconCircle,
                    decoration: BoxDecoration(
                      color: colors.unreadSurface,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _icon,
                      size: AppSpacing.emptyIconSize,
                      color: colors.primary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    _headingKey.tr(),
                    textAlign: TextAlign.center,
                    style: textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    _descriptionKey.tr(),
                    textAlign: TextAlign.center,
                    style: textTheme.bodySmall?.copyWith(fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
