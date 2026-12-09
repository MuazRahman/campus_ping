import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../domain/entities/notice.dart';

/// Directional swipe wrapper around a notice card.
///
/// Swipe right to mark read, swipe left to mark unread. The card always snaps
/// back into place; read-state changes and Undo are handled by the controller.
class SwipeableNotice extends StatelessWidget {
  const SwipeableNotice({
    required this.notice,
    required this.onSwipe,
    required this.child,
    super.key,
  });

  final Notice notice;

  /// Called with the target read state: `true` for read, `false` for unread.
  final Future<void> Function(bool isRead) onSwipe;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Semantics(
      customSemanticsActions: <CustomSemanticsAction, VoidCallback>{
        if (notice.isUnread)
          CustomSemanticsAction(label: 'a11y_mark_read'.tr()): () =>
              onSwipe(true)
        else
          CustomSemanticsAction(label: 'a11y_mark_unread'.tr()): () =>
              onSwipe(false),
      },
      child: Dismissible(
        key: ValueKey<String>('swipe_${notice.id}'),
        // Both directions stay available so the gesture map never changes
        // mid-save; no-op directions simply snap back without a snackbar.
        direction: DismissDirection.horizontal,
        background: _SwipeBackground(
          alignment: Alignment.centerLeft,
          color: colors.primary,
          onColor: colors.onPrimary,
          icon: Icons.done_rounded,
          label: 'swipe_mark_read'.tr(),
        ),
        secondaryBackground: _SwipeBackground(
          alignment: Alignment.centerRight,
          color: colors.textSecondary,
          onColor: colors.background,
          icon: Icons.mark_email_unread_outlined,
          label: 'swipe_mark_unread'.tr(),
        ),
        confirmDismiss: (direction) async {
          await onSwipe(direction == DismissDirection.startToEnd);
          // Keep the card in the list; the read state change is the result.
          return false;
        },
        child: child,
      ),
    );
  }
}

class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({
    required this.alignment,
    required this.color,
    required this.onColor,
    required this.icon,
    required this.label,
  });

  final Alignment alignment;
  final Color color;
  final Color onColor;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ExcludeSemantics(
      child: Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
        ),
        child: Align(
          alignment: alignment,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(icon, color: onColor, size: AppSpacing.iconSize),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  label,
                  style: textTheme.labelLarge?.copyWith(color: onColor),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
