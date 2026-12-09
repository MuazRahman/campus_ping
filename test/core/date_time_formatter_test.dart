import 'package:campus_ping/core/utils/date_time_formatter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
  });

  group('parseTimeOfDay', () {
    test('parses HH:mm:ss onto the reference date', () {
      final reference = DateTime(2026, 12, 9, 12);
      final parsed = DateTimeFormatter.parseTimeOfDay(
        '09:45:00',
        reference: reference,
      );

      expect(parsed, DateTime(2026, 12, 9, 9, 45));
    });

    test('accepts HH:mm without seconds', () {
      final parsed = DateTimeFormatter.parseTimeOfDay(
        '07:05',
        reference: DateTime(2026, 12, 9, 12),
      );

      expect(parsed, DateTime(2026, 12, 9, 7, 5));
    });

    test('returns null for invalid values', () {
      expect(DateTimeFormatter.parseTimeOfDay('nope'), isNull);
      expect(DateTimeFormatter.parseTimeOfDay('25:00:00'), isNull);
      expect(DateTimeFormatter.parseTimeOfDay('12:61:00'), isNull);
    });
  });

  group('relativeTime', () {
    final now = DateTime(2026, 12, 9, 12);

    test('shows just now under one minute', () {
      final result = DateTimeFormatter.relativeTime('11:59:40', now: now);
      expect(result.kind, RelativeTimeKind.justNow);
    });

    test('shows minutes under an hour', () {
      final result = DateTimeFormatter.relativeTime('11:35:00', now: now);
      expect(result.kind, RelativeTimeKind.minutes);
      expect(result.value, 25);
    });

    test('shows hours under a day', () {
      final result = DateTimeFormatter.relativeTime('10:00:00', now: now);
      expect(result.kind, RelativeTimeKind.hours);
      expect(result.value, 2);
    });

    test('treats a future time-of-day as yesterday', () {
      final result = DateTimeFormatter.relativeTime(
        '23:00:00',
        now: DateTime(2026, 12, 9, 0, 30),
      );
      expect(result.kind, RelativeTimeKind.yesterday);
      expect(result.date, DateTime(2026, 12, 8, 23));
    });

    test('treats an evening time as yesterday when read at noon', () {
      final result = DateTimeFormatter.relativeTime('19:00:00', now: now);
      expect(result.kind, RelativeTimeKind.yesterday);
    });

    test('shows a weekday when older than yesterday', () {
      // Force the difference by using a reference more than a day later is
      // impossible with time-only data, so verify the weekday fallback via
      // a direct call on a DateTime.
      final label = DateTimeFormatter.weekdayShort(DateTime(2026, 12, 7), 'en');
      expect(label, 'Mon');
    });
  });
}
