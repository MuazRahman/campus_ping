import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../domain/entities/notice.dart';
import 'attachment_chip.dart';

/// Full notice body shown inside an expanded card.
class ExpandedNoticeContent extends StatelessWidget {
  const ExpandedNoticeContent({required this.notice, super.key});

  final Notice notice;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final languageCode = context.locale.languageCode;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: Divider(height: 1, thickness: 1),
        ),
        Text(
          notice.bodyFor(languageCode),
          style: textTheme.bodyMedium?.copyWith(color: colors.textPrimary),
        ),
        if (notice.hasAttachment) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          Align(
            alignment: Alignment.centerLeft,
            child: AttachmentChip(url: notice.attachmentUrl!),
          ),
        ],
        const SizedBox(height: AppSpacing.xs),
      ],
    );
  }
}
