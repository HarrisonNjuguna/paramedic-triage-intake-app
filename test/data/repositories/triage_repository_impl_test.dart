import 'package:flutter_test/flutter_test.dart';
import 'package:paramedic_triage_intake/data/local/in_memory_triage_local_data_source.dart';
import 'package:paramedic_triage_intake/data/remote/mock_triage_remote_data_source.dart';
import 'package:paramedic_triage_intake/data/repositories/triage_repository_impl.dart';
import 'package:paramedic_triage_intake/data/services/sync_service.dart';
import 'package:paramedic_triage_intake/domain/models/submission_result.dart';
import 'package:paramedic_triage_intake/domain/models/sync_state.dart';
import 'package:paramedic_triage_intake/domain/models/triage_status.dart';
import 'package:uuid/uuid.dart';

import '../../helpers/fake_connectivity_service.dart';

void main() {
  group('TriageRepositoryImpl', () {
    late InMemoryTriageLocalDataSource local;
    late FakeConnectivityService connectivity;
    late MockTriageRemoteDataSource remote;
    late SyncService syncService;
    late TriageRepositoryImpl repository;

    setUp(() {
      local = InMemoryTriageLocalDataSource();
      connectivity = FakeConnectivityService(initiallyConnected: false);
      remote = MockTriageRemoteDataSource(
        delay: Duration.zero,
        failureRate: 0,
      );
      syncService = SyncService(
        localDataSource: local,
        remoteDataSource: remote,
        connectivityService: connectivity,
      );
      repository = TriageRepositoryImpl(
        localDataSource: local,
        connectivityService: connectivity,
        syncService: syncService,
        uuid: const Uuid(),
      );
    });

    tearDown(() {
      connectivity.dispose();
      syncService.dispose();
    });

    test('saves locally when offline without throwing', () async {
      final result = await repository.submitTriage(
        patientName: 'John Doe',
        conditionDescription: 'Chest pain and shortness of breath',
        priorityLevel: 1,
        status: TriageStatus.pending,
      );

      expect(result.outcome, SubmissionOutcome.savedOffline);

      final pending = await repository.getPendingRecords();
      expect(pending, hasLength(1));
      expect(pending.first.patientName, 'John Doe');
      expect(pending.first.syncState, SyncState.pending);
    });

    test('triggers background sync when online', () async {
      connectivity.setConnected(true);

      await repository.submitTriage(
        patientName: 'Jane Doe',
        conditionDescription: 'Minor laceration on arm',
        priorityLevel: 4,
        status: TriageStatus.inTransit,
      );

      await Future<void>.delayed(const Duration(milliseconds: 50));

      final records = await repository.getAllRecords();
      expect(records, hasLength(1));
      expect(records.first.syncState, SyncState.synced);
      expect(remote.submittedPayloads, hasLength(1));
    });
  });
}
