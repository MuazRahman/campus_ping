import 'package:easy_localization/easy_localization.dart';

import '../../core/utils/date_time_formatter.dart';

extension RelativeTimeL10n on RelativeTime {
  /// Localized human label such as "2 h ago", "Yesterday" or "Mon".
  ///
  /// [languageCode] comes from the active Easy Localization locale.
  String trLabel(String languageCode) {
    switch (kind) {
      case RelativeTimeKind.justNow:
        return 'time_just_now'.tr();
      case RelativeTimeKind.minutes:
        return 'time_minutes_ago'.tr(
          namedArgs: <String, String>{'count': '$value'},
        );
      case RelativeTimeKind.hours:
        return 'time_hours_ago'.tr(
          namedArgs: <String, String>{'count': '$value'},
        );
      case RelativeTimeKind.yesterday:
        return 'time_yesterday'.tr();
      case RelativeTimeKind.weekday:
        return DateTimeFormatter.weekdayShort(
          date ?? DateTime.now(),
          languageCode,
        );
    }
  }
}

extension CategoryL10n on String {
  static const Set<String> _knownCategories = <String>{
    'classes',
    'exams',
    'general',
  };

  /// Localized category label (translation keys mirror category values).
  String trCategory() => _knownCategories.contains(this) ? this.tr() : this;
}
