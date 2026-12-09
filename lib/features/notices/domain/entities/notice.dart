import 'package:freezed_annotation/freezed_annotation.dart';

part 'notice.freezed.dart';

/// Immutable domain entity. Independent of Flutter, Dio and localization.
@freezed
abstract class Notice with _$Notice {
  const factory Notice({
    required String id,
    required String category,
    required String titleEn,
    required String titleBn,
    required String bodyEn,
    required String bodyBn,
    required String publishedAt,
    @Default(false) bool isRead,
    String? attachmentUrl,
  }) = _Notice;

  const Notice._();

  bool get isUnread => !isRead;

  bool get hasAttachment =>
      attachmentUrl != null && attachmentUrl!.trim().isNotEmpty;

  /// Selects the localized title for the active language.
  String titleFor(String languageCode) =>
      languageCode == 'bn' ? titleBn : titleEn;

  /// Selects the localized body for the active language.
  String bodyFor(String languageCode) => languageCode == 'bn' ? bodyBn : bodyEn;
}
