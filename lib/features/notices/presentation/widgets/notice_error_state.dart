import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';

/// Fetch error with a Retry action.
class NoticeErrorState extends StatelessWidget {
  const NoticeErrorState({required this.onRetry, super.key});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.section),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: AppSpacing.emptyIconCircle,
              height: AppSpacing.emptyIconCircle,
              decoration: BoxDecoration(
                color: colors.errorSurface,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.warning_amber_rounded,
                size: AppSpacing.emptyIconSize,
                color: colors.error,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(
              'load_error'.tr(),
              textAlign: TextAlign.center,
              style: textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'load_error_description'.tr(),
              textAlign: TextAlign.center,
              style: textTheme.bodySmall?.copyWith(fontSize: 13),
            ),
            const SizedBox(height: AppSpacing.xl),
            FilledButton(onPressed: onRetry, child: Text('retry'.tr())),
          ],
        ),
      ),
    );
  }
}
