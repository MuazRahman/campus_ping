import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../storage/local_storage_service.dart';

part 'core_providers.g.dart';

/// Overridden in `main()` with the real instance and in tests with mocks.
@Riverpod(keepAlive: true)
SharedPreferences sharedPreferences(Ref ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden');
}

@Riverpod(keepAlive: true)
LocalStorageService localStorage(Ref ref) {
  return LocalStorageService(ref.watch(sharedPreferencesProvider));
}
