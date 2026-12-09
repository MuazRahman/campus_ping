import 'package:intl/intl.dart';

enum RelativeTimeKind { justNow, minutes, hours, yesterday, weekday }

/// A locale-free description of how long ago a notice was published.
///
/// The presentation layer turns this into localized text, which keeps this
/// utility pure and easy to unit test.
class RelativeTime {
  const RelativeTime(this.kind, {this.value = 0, this.date});

  final RelativeTimeKind kind;
  final int value;

  /// Actual date, only relevant for [RelativeTimeKind.weekday].
  final DateTime? date;
}

abstract final class DateTimeFormatter {
  static final RegExp _timePattern = RegExp(
    r'^(\d{1,2}):(\d{2})(?::(\d{2}))?$',
  );

  /// Parses `HH:mm` / `HH:mm:ss` into a [DateTime] anchored on [reference]'s
  /// date. Returns `null` when the value cannot be parsed.
  static DateTime? parseTimeOfDay(String value, {DateTime? reference}) {
    final match = _timePattern.firstMatch(value.trim());
    if (match == null) return null;

    final now = reference ?? DateTime.now();
    final hour = int.tryParse(match.group(1)!);
    final minute = int.tryParse(match.group(2)!);
    final second = int.tryParse(match.group(3) ?? '0');
    if (hour == null || minute == null || second == null) return null;
    if (hour > 23 || minute > 59 || second > 59) return null;

    return DateTime(now.year, now.month, now.day, hour, minute, second);
  }

  /// Interprets the mock `published_at` time-of-day against [now] and returns
  /// a relative description.
  static RelativeTime relativeTime(String publishedAt, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    final published = parseTimeOfDay(publishedAt, reference: reference);

    if (published == null) {
      return const RelativeTime(RelativeTimeKind.justNow);
    }

    // The mock data stores a time of day, not a date. A time that is in the
    // "future" today can only belong to the previous day, so label it
    // "Yesterday" (matching the design reference).
    if (published.isAfter(reference.add(const Duration(minutes: 5)))) {
      return RelativeTime(
        RelativeTimeKind.yesterday,
        date: published.subtract(const Duration(days: 1)),
      );
    }

    final difference = reference.difference(published);
    if (difference.isNegative) {
      return const RelativeTime(RelativeTimeKind.justNow);
    }
    if (difference.inMinutes < 1) {
      return const RelativeTime(RelativeTimeKind.justNow);
    }
    if (difference.inMinutes < 60) {
      return RelativeTime(
        RelativeTimeKind.minutes,
        value: difference.inMinutes,
      );
    }
    if (difference.inHours < 24) {
      return RelativeTime(RelativeTimeKind.hours, value: difference.inHours);
    }

    final today = DateTime(reference.year, reference.month, reference.day);
    final publishedDay = DateTime(
      published.year,
      published.month,
      published.day,
    );
    if (today.difference(publishedDay).inDays <= 1) {
      return RelativeTime(RelativeTimeKind.yesterday, date: published);
    }

    return RelativeTime(RelativeTimeKind.weekday, date: published);
  }

  /// Short weekday name (e.g. `Mon`) localized through `intl`.
  static String weekdayShort(DateTime date, String languageCode) =>
      DateFormat.E(languageCode).format(date);
}
