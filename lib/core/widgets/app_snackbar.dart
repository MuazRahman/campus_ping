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
    required VoidCallback onRetry,
  }) {
    show(
      context: context,
      message: (isRefresh ? 'refresh_failed' : 'save_failed').tr(),
      actionLabel: 'retry'.tr(),
      onAction: onRetry,
    );
  }
}
