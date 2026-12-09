import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

/// Reusable snackbar presentation. Never shows raw errors.
abstract final class AppSnackbar {
  static void show({
    required BuildContext context,
    required String message,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: actionLabel != null && onAction != null
              ? SnackBarAction(
                  label: actionLabel.toUpperCase(),
                  onPressed: onAction,
                )
              : null,
        ),
      );
  }

  /// Shows the localized save/rollback failure with a Retry action.
  static void showSaveFailure(
    BuildContext context, {
    required bool isRefresh,
    required bool isUnread,
    required VoidCallback onRetry,
  }) {
    final messageKey = isRefresh
        ? 'refresh_failed'
        : (isUnread ? 'save_unread_failed' : 'save_failed');
    show(
      context: context,
      message: messageKey.tr(),
      actionLabel: 'retry'.tr(),
      onAction: onRetry,
    );
  }

  /// Confirms a swipe read-state change and offers Undo.
  static void showReadStatus(
    BuildContext context, {
    required bool isRead,
    required VoidCallback onUndo,
  }) {
    show(
      context: context,
      message: (isRead ? 'marked_read' : 'marked_unread').tr(),
      actionLabel: 'undo'.tr(),
      onAction: onUndo,
    );
  }
}
