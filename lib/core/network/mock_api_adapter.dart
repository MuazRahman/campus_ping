import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import 'mock_api_handler.dart';

/// Dio [HttpClientAdapter] that serves responses from a [MockApiHandler].
///
/// Using an adapter (instead of interceptors) keeps the real Dio pipeline -
/// status codes, delays and error handling behave exactly like a network call.
class MockApiAdapter implements HttpClientAdapter {
  MockApiAdapter(this._handler);

  final MockApiHandler _handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final result = await _handler.handle(
      method: options.method,
      path: options.path,
      query: options.queryParameters,
    );

    return ResponseBody.fromString(
      jsonEncode(result.body),
      result.statusCode,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
