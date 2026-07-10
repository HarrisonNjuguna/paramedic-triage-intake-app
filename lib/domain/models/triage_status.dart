enum TriageStatus {
  pending,
  inTransit;

  String get label {
    switch (this) {
      case TriageStatus.pending:
        return 'Pending';
      case TriageStatus.inTransit:
        return 'In-Transit';
    }
  }

  String get storageKey {
    switch (this) {
      case TriageStatus.pending:
        return 'pending';
      case TriageStatus.inTransit:
        return 'in_transit';
    }
  }

  static TriageStatus fromStorageKey(String key) {
    switch (key) {
      case 'in_transit':
        return TriageStatus.inTransit;
      case 'pending':
      default:
        return TriageStatus.pending;
    }
  }
}
