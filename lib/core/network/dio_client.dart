import 'package:dio/dio.dart';

import '../constants/app_constants.dart';
import 'mock_api_adapter.dart';

/// Builds the single Dio client used by the app, wired to the mock adapter.
Dio createMockDio(MockApiAdapter adapter) {
  final dio = Dio(
    BaseOptions(
      baseUrl: AppConstants.apiBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 10),
      responseType: ResponseType.json,
      headers: const <String, dynamic>{'Accept': 'application/json'},
    ),
  );
  dio.httpClientAdapter = adapter;
  return dio;
}
