import 'package:dio/dio.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/network/mock_api_adapter.dart';
import '../../../core/storage/local_storage_service.dart';
import '../data/datasources/mock_api_controls.dart';
import '../data/datasources/notice_local_datasource.dart';
import '../data/datasources/notice_mock_api.dart';
import '../data/datasources/notice_remote_datasource.dart';
import '../data/repositories/notice_repository_impl.dart';
import '../domain/repositories/notice_repository.dart';
import '../domain/usecases/notice_use_cases.dart';

part 'providers.g.dart';

/// Overridden in `main()` with the real instance and in tests with mocks.
@Riverpod(keepAlive: true)
SharedPreferences sharedPreferences(Ref ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden');
}

@Riverpod(keepAlive: true)
LocalStorageService localStorage(Ref ref) {
  return LocalStorageService(ref.watch(sharedPreferencesProvider));
}

/// Debug-only switches shared by the mock API and the debug panel.
@Riverpod(keepAlive: true)
MockApiControls mockApiControls(Ref ref) => MockApiControls();

@Riverpod(keepAlive: true)
NoticeLocalDataSource noticeLocalDataSource(Ref ref) {
  return NoticeLocalDataSource(
    ref.watch(localStorageProvider),
    () => rootBundle.loadString(AppConstants.noticesAssetPath),
  );
}

@Riverpod(keepAlive: true)
NoticeMockApi noticeMockApi(Ref ref) {
  return NoticeMockApi(
    ref.watch(noticeLocalDataSourceProvider).loadSeedJson,
    controls: ref.watch(mockApiControlsProvider),
  );
}

@Riverpod(keepAlive: true)
Dio dio(Ref ref) {
  return createMockDio(MockApiAdapter(ref.watch(noticeMockApiProvider)));
}

@Riverpod(keepAlive: true)
NoticeRemoteDataSource noticeRemoteDataSource(Ref ref) {
  return NoticeRemoteDataSource(ref.watch(dioProvider));
}

@Riverpod(keepAlive: true)
NoticeRepository noticeRepository(Ref ref) {
  return NoticeRepositoryImpl(
    ref.watch(noticeRemoteDataSourceProvider),
    ref.watch(noticeLocalDataSourceProvider),
  );
}

@Riverpod(keepAlive: true)
NoticeUseCases noticeUseCases(Ref ref) {
  return NoticeUseCases(ref.watch(noticeRepositoryProvider));
}
