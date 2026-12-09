import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../di/providers.dart';

/// Debug-only bottom sheet with the deterministic mock failure switches.
///
/// Opened by long-pressing the screen title; never reachable in release
/// builds because the long-press callback is only wired in debug mode.
Future<void> showMockDebugPanel(BuildContext context, WidgetRef ref) {
  final controls = ref.read(mockApiControlsProvider);

  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (context, setState) {
          final textTheme = Theme.of(context).textTheme;

          Widget toggle({
            required String titleKey,
            required bool value,
            required ValueChanged<bool> onChanged,
          }) {
            return SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(titleKey.tr(), style: textTheme.labelMedium),
              value: value,
              onChanged: (next) => setState(() => onChanged(next)),
            );
          }

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text('debug_title'.tr(), style: textTheme.titleLarge),
                  const SizedBox(height: AppSpacing.xs),
                  Text('debug_hint'.tr(), style: textTheme.bodySmall),
                  const SizedBox(height: AppSpacing.sm),
                  toggle(
                    titleKey: 'debug_fail_load',
                    value: controls.failNextLoad,
                    onChanged: (value) => controls.failNextLoad = value,
                  ),
                  toggle(
                    titleKey: 'debug_fail_single',
                    value: controls.failNextSingleSave,
                    onChanged: (value) => controls.failNextSingleSave = value,
                  ),
                  toggle(
                    titleKey: 'debug_fail_bulk',
                    value: controls.failNextBulkSave,
                    onChanged: (value) => controls.failNextBulkSave = value,
                  ),
                  toggle(
                    titleKey: 'debug_return_empty',
                    value: controls.returnEmptyNotices,
                    onChanged: (value) => controls.returnEmptyNotices = value,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: TextButton(
                          onPressed: () => setState(controls.reset),
                          child: Text('debug_reset'.tr()),
                        ),
                      ),
                      Expanded(
                        child: TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text('debug_close'.tr()),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}
