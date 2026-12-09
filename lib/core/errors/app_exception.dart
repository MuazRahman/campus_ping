/// Exception thrown inside the data layer (HTTP, storage, parsing).
///
/// Repositories translate these into [Failure]s so the rest of the app never
/// depends on Dio or SharedPreferences specifics.
class AppException implements Exception {
  const AppException(this.message, {this.statusCode, this.cause});

  final String message;
  final int? statusCode;
  final Object? cause;

  @override
  String toString() =>
      'AppException($message${statusCode == null ? '' : ', $statusCode'})';
}
