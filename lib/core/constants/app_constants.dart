/// Application-wide constants.
///
/// User-facing text must never live here - all strings belong to the
/// localization files under `assets/translations`.
abstract final class AppConstants {
  static const String noticesRoute = '/notices';

  static const String noticesAssetPath = 'assets/data/notices.json';
  static const String translationsPath = 'assets/translations';

  /// Shared Preferences key holding the persisted read flags.
  static const String readFlagsKey = 'campus_ping.read_flags.v1';

  /// Shared Preferences key holding the user's explicit theme override.
  static const String themeModeKey = 'campus_ping.theme_mode.v1';

  /// Base URL used by the mocked Dio client. Never contacted for real.
  static const String apiBaseUrl = 'https://mock.campusping.local';

  /// Mock network delay for `GET /notices`.
  ///
  /// Defaults to 5 seconds to satisfy the assessment's loading-state
  /// verification. Override at build time with:
  /// `flutter run --dart-define=MOCK_DELAY_MS=500`
  static const int mockLoadDelayMs = int.fromEnvironment(
    'MOCK_DELAY_MS',
    defaultValue: 5000,
  );

  /// Mock network delay for read-status saves. Keep this short so the
  /// optimistic-update demo stays pleasant.
  static const int mockSaveDelayMs = int.fromEnvironment(
    'MOCK_SAVE_DELAY_MS',
    defaultValue: 600,
  );

  static const Duration mockLoadDelay = Duration(milliseconds: mockLoadDelayMs);
  static const Duration mockSaveDelay = Duration(milliseconds: mockSaveDelayMs);
}
