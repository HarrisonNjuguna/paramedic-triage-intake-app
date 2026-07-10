import 'package:flutter_test/flutter_test.dart';
import 'package:paramedic_triage_intake/domain/models/sync_state.dart';
import 'package:paramedic_triage_intake/domain/models/triage_record.dart';
import 'package:paramedic_triage_intake/domain/models/triage_status.dart';

void main() {
  group('TriageRecord', () {
    test('isCritical returns true for priority 1 and 2', () {
      final p1 = TriageRecord.create(
        id: '1',
        patientName: 'A',
        conditionDescription: 'Critical trauma',
        priorityLevel: 1,
        status: TriageStatus.pending,
      );
      final p2 = p1.copyWith(priorityLevel: 2);
      final p3 = p1.copyWith(priorityLevel: 3);

      expect(p1.isCritical, isTrue);
      expect(p2.isCritical, isTrue);
      expect(p3.isCritical, isFalse);
    });

    test('needsSync is true for pending and failed states', () {
      final record = TriageRecord.create(
        id: '1',
        patientName: 'A',
        conditionDescription: 'Condition',
        priorityLevel: 3,
        status: TriageStatus.pending,
      );

      expect(record.needsSync, isTrue);
      expect(record.copyWith(syncState: SyncState.synced).needsSync, isFalse);
      expect(record.copyWith(syncState: SyncState.failed).needsSync, isTrue);
    });

    test('serializes and deserializes correctly', () {
      final original = TriageRecord.create(
        id: 'abc-123',
        patientName: 'Jane Smith',
        conditionDescription: 'Compound fracture',
        priorityLevel: 2,
        status: TriageStatus.inTransit,
      );

      final restored = TriageRecord.fromJson(original.toJson());

      expect(restored.id, original.id);
      expect(restored.patientName, original.patientName);
      expect(restored.conditionDescription, original.conditionDescription);
      expect(restored.priorityLevel, original.priorityLevel);
      expect(restored.status, original.status);
    });

    test('toApiPayload includes required fields', () {
      final record = TriageRecord.create(
        id: 'xyz',
        patientName: 'Bob',
        conditionDescription: 'Stroke symptoms',
        priorityLevel: 1,
        status: TriageStatus.pending,
      );

      final payload = record.toApiPayload();

      expect(payload['patientName'], 'Bob');
      expect(payload['priorityLevel'], 1);
      expect(payload['status'], 'pending');
      expect(payload['clientId'], 'xyz');
      expect(payload['submittedAt'], isNotEmpty);
    });
  });
}
