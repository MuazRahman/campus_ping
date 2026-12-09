import 'package:connectivity_plus/connectivity_plus.dart';

/// Answers whether the device currently has a network connection.
///
/// The app talks to a local mock API, but the assessment's acceptance test
/// expects airplane mode to surface the error state, so the repository checks
/// connectivity before every simulated request.
abstract interface class NetworkStatus {
  Future<bool> get isOnline;
}

/// Always online. Used by unit tests and as the repository's safe default.
class AlwaysOnlineNetworkStatus implements NetworkStatus {
  const AlwaysOnlineNetworkStatus();

  @override
  Future<bool> get isOnline async => true;
}

/// Real connectivity through `connectivity_plus`.
///
/// Fails open: if the platform plugin is unavailable (for example in a plain
/// Dart unit test), the mock API is allowed to answer instead of blocking the
/// whole app.
class ConnectivityNetworkStatus implements NetworkStatus {
  ConnectivityNetworkStatus({Connectivity? connectivity})
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  @override
  Future<bool> get isOnline async {
    try {
      final results = await _connectivity.checkConnectivity().timeout(
        const Duration(seconds: 2),
      );
      return results.any((result) => result != ConnectivityResult.none);
    } catch (_) {
      return true;
    }
  }
}
