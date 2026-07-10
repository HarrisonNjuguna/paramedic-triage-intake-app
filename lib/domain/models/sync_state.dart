enum SyncState {
  pending,
  syncing,
  synced,
  failed;

  String get storageKey => name;

  static SyncState fromStorageKey(String key) {
    return SyncState.values.firstWhere(
      (state) => state.name == key,
      orElse: () => SyncState.pending,
    );
  }
}
