import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';

/// Bonus feature: chip shown when a notice carries a link.
class AttachmentChip extends StatelessWidget {
  const AttachmentChip({required this.url, super.key});

  final String url;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Tooltip(
      message: url,
      child: Chip(
        avatar: Icon(Icons.link_rounded, size: 18, color: colors.primary),
        label: Text('attachment'.tr(), style: textTheme.labelMedium),
        labelPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        backgroundColor: colors.unreadSurface,
        side: BorderSide(color: colors.outline),
        shape: const StadiumBorder(),
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}
