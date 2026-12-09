/// High-level failure types exposed to the presentation layer.
///
/// Messages are intentionally absent: the UI always shows a localized,
/// human-friendly message and never raw exception details.
enum FailureKind { load, refresh, save, bulkSave, storage, unknown }

class Failure implements Exception {
  const Failure(this.kind, {this.noticeId, this.targetRead, this.cause});

  final FailureKind kind;

  /// Set for single-notice save failures so retry can target the same item.
  final String? noticeId;

  /// The read state the failed save was trying to reach. Retry re-applies it.
  final bool? targetRead;

  /// Original error, kept for logs/tests only. Never shown to the user.
  final Object? cause;

  @override
  String toString() => 'Failure($kind${noticeId == null ? '' : ', $noticeId'})';
}
