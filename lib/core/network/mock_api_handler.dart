/// Minimal contract between the mock HTTP adapter and any fake API.
///
/// Lives in `core` so the adapter never depends on a feature package.
class MockApiResult {
  const MockApiResult(this.statusCode, this.body);

  final int statusCode;
  final Object? body;
}

abstract interface class MockApiHandler {
  Future<MockApiResult> handle({
    required String method,
    required String path,
    Map<String, dynamic> query,
  });
}
