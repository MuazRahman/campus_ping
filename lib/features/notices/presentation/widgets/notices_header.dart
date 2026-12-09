import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../app/widgets/settings_menu_button.dart';

/// Header row: screen title + Mark all read action + settings menu.
class NoticesHeader extends StatelessWidget {
  const NoticesHeader({
    required this.unreadCount,
    required this.isBusy,
    required this.onMarkAllRead,
    this.onDebugLongPress,
    super.key,
  });

  final int unreadCount;
  final bool isBusy;
  final VoidCallback onMarkAllRead;
  final VoidCallback? onDebugLongPress;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.sm,
        AppSpacing.lg,
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onLongPress: onDebugLongPress,
              child: Text(
                'notices'.tr(),
                style: textTheme.headlineSmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          if (unreadCount > 0)
            TextButton(
              onPressed: isBusy ? null : onMarkAllRead,
              child: Text('mark_all_read'.tr()),
            ),
          const SettingsMenuButton(),
        ],
      ),
    );
  }
}
