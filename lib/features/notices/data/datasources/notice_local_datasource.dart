import '../../../../core/storage/local_storage_service.dart';

/// Local data access: the bundled JSON seed and persisted read flags.
class NoticeLocalDataSource {
  NoticeLocalDataSource(this._storage, this._loadAsset);

  final LocalStorageService _storage;
  final Future<String> Function() _loadAsset;

  /// Raw contents of `assets/data/notices.json`; consumed by the mock API.
  Future<String> loadSeedJson() => _loadAsset();

  /// Locally persisted read flags - authoritative during merges.
  Map<String, bool> readFlags() => _storage.readFlags();

  Future<void> saveReadFlags(Map<String, bool> flags) =>
      _storage.saveReadFlags(flags);
}
