import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';

/// Thin abstraction over SharedPreferences.
///
/// Only read flags are persisted - never notice content.
class LocalStorageService {
  LocalStorageService(this._preferences);

  final SharedPreferences _preferences;

  /// Returns the persisted read flags keyed by notice id.
  Map<String, bool> readFlags() {
    final raw = _preferences.getString(AppConstants.readFlagsKey);
    if (raw == null || raw.isEmpty) return <String, bool>{};

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return <String, bool>{};
      return <String, bool>{
        for (final entry in decoded.entries)
          entry.key.toString(): entry.value == true,
      };
    } on FormatException {
      return <String, bool>{};
    }
  }

  Future<void> saveReadFlags(Map<String, bool> flags) async {
    await _preferences.setString(AppConstants.readFlagsKey, jsonEncode(flags));
  }
}
