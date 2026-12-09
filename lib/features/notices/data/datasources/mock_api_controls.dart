/// Debug-only switches understood by the mock API.
///
/// Each "fail next ..." flag fails exactly one corresponding operation and
/// then resets itself. There are no random failures anywhere in the app.
class MockApiControls {
  bool failNextLoad = false;
  bool failNextSingleSave = false;
  bool failNextBulkSave = false;

  /// When enabled, `GET /notices` answers with an empty collection so the
  /// general empty state can be demonstrated.
  bool returnEmptyNotices = false;

  bool get anyFailureArmed =>
      failNextLoad || failNextSingleSave || failNextBulkSave;

  void reset() {
    failNextLoad = false;
    failNextSingleSave = false;
    failNextBulkSave = false;
    returnEmptyNotices = false;
  }
}
