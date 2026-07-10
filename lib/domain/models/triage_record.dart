import 'triage_status.dart';
import 'sync_state.dart';

class TriageRecord {
  const TriageRecord({
    required this.id,
    required this.patientName,
    required this.conditionDescription,
    required this.priorityLevel,
    required this.status,
    required this.createdAt,
    this.syncState = SyncState.pending,
    this.retryCount = 0,
  });

  final String id;
  final String patientName;
  final String conditionDescription;
  final int priorityLevel;
  final TriageStatus status;
  final DateTime createdAt;
  final SyncState syncState;
  final int retryCount;

  bool get isCritical => priorityLevel <= 2;
  bool get needsSync =>
      syncState == SyncState.pending || syncState == SyncState.failed;

  TriageRecord copyWith({
    String? id,
    String? patientName,
    String? conditionDescription,
    int? priorityLevel,
    TriageStatus? status,
    DateTime? createdAt,
    SyncState? syncState,
    int? retryCount,
  }) {
    return TriageRecord(
      id: id ?? this.id,
      patientName: patientName ?? this.patientName,
      conditionDescription: conditionDescription ?? this.conditionDescription,
      priorityLevel: priorityLevel ?? this.priorityLevel,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      syncState: syncState ?? this.syncState,
      retryCount: retryCount ?? this.retryCount,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'patientName': patientName,
      'conditionDescription': conditionDescription,
      'priorityLevel': priorityLevel,
      'status': status.storageKey,
      'createdAt': createdAt.toIso8601String(),
      'syncState': syncState.storageKey,
      'retryCount': retryCount,
    };
  }

  Map<String, dynamic> toApiPayload() {
    return {
      'patientName': patientName,
      'conditionDescription': conditionDescription,
      'priorityLevel': priorityLevel,
      'status': status.storageKey,
      'clientId': id,
      'submittedAt': createdAt.toIso8601String(),
    };
  }

  factory TriageRecord.fromJson(Map<String, dynamic> json) {
    return TriageRecord(
      id: json['id'] as String,
      patientName: json['patientName'] as String,
      conditionDescription: json['conditionDescription'] as String,
      priorityLevel: json['priorityLevel'] as int,
      status: TriageStatus.fromStorageKey(json['status'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
      syncState: SyncState.fromStorageKey(json['syncState'] as String? ?? 'pending'),
      retryCount: json['retryCount'] as int? ?? 0,
    );
  }

  factory TriageRecord.create({
    required String id,
    required String patientName,
    required String conditionDescription,
    required int priorityLevel,
    required TriageStatus status,
  }) {
    return TriageRecord(
      id: id,
      patientName: patientName.trim(),
      conditionDescription: conditionDescription.trim(),
      priorityLevel: priorityLevel,
      status: status,
      createdAt: DateTime.now().toUtc(),
    );
  }
}
