import 'package:dio/dio.dart';

import '../../../../core/errors/app_exception.dart';
import '../models/notice_model.dart';

/// Remote data access through Dio. All HTTP details stay in this layer.
class NoticeRemoteDataSource {
  NoticeRemoteDataSource(this._dio);

  final Dio _dio;

  Future<List<NoticeModel>> fetchNotices({bool unreadOnly = false}) async {
    try {
      final response = await _dio.get<dynamic>(
        '/notices',
        queryParameters: unreadOnly
            ? <String, dynamic>{'filter': 'unread'}
            : null,
      );

      final data = response.data;
      if (data is! Map) {
        throw const AppException('Unexpected response shape');
      }

      final items = (data['notices'] as List?) ?? const <dynamic>[];
      return <NoticeModel>[
        for (final item in items)
          if (item is Map)
            NoticeModel.fromJson(Map<String, dynamic>.from(item)),
      ];
    } on DioException catch (error) {
      throw _toAppException(error);
    } on AppException {
      rethrow;
    } catch (error) {
      throw AppException('Failed to parse notices', cause: error);
    }
  }

  Future<void> setNoticeRead(String id, {required bool isRead}) async {
    try {
      await _dio.post<dynamic>('/notices/$id/${isRead ? 'read' : 'unread'}');
    } on DioException catch (error) {
      throw _toAppException(error);
    }
  }

  Future<int> markAllAsRead() async {
    try {
      final response = await _dio.post<dynamic>('/notices/read-all');
      final data = response.data;
      if (data is Map && data['updated'] is int) {
        return data['updated'] as int;
      }
      return 0;
    } on DioException catch (error) {
      throw _toAppException(error);
    }
  }

  AppException _toAppException(DioException error) {
    final statusCode = error.response?.statusCode;
    final type = error.type;

    if (type == DioExceptionType.connectionError ||
        type == DioExceptionType.connectionTimeout ||
        type == DioExceptionType.receiveTimeout ||
        type == DioExceptionType.sendTimeout) {
      return AppException(
        'Network unavailable',
        statusCode: statusCode,
        cause: error,
      );
    }

    return AppException(
      'Mock API request failed',
      statusCode: statusCode,
      cause: error,
    );
  }
}
