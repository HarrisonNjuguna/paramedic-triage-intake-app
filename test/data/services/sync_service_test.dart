import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:paramedic_triage_intake/data/local/in_memory_triage_local_data_source.dart';
import 'package:paramedic_triage_intake/data/remote/mock_triage_remote_data_source.dart';
import 'package:paramedic_triage_intake/data/services/sync_service.dart';
import 'package:paramedic_triage_intake/domain/models/sync_state.dart';
import 'package:paramedic_triage_intake/domain/models/triage_record.dart';
import 'package:paramedic_triage_intake/domain/models/triage_status.dart';
import 'package:paramedic_triage_intake/domain/repositories/triage_remote_data_source.dart';

import '../../helpers/fake_connectivity_service.dart';

void main() {
  group('SyncService', () {
    late InMemoryTriageLocalDataSource local;
    late FakeConnectivityService connectivity;
    late SyncService syncService;

    TriageRecord makeRecord(String id) => TriageRecord.create(
          id: id,
          patientName: 'Patient $id',
          conditionDescription: 'Test condition for $id',
          priorityLevel: 3,
          status: TriageStatus.pending,
        );

    setUp(() {
      local = InMemoryTriageLocalDataSource();
      connectivity = FakeConnectivityService(initiallyConnected: true);
    });

    tearDown(() {
      connectivity.dispose();
      syncService.dispose();
    });

    test('uploads all pending records when online', () async {
      final remote = MockTriageRemoteDataSource(
        delay: Duration.zero,
        failureRate: 0,
      );
      syncService = SyncService(
        localDataSource: local,
        remoteDataSource: remote,
        connectivityService: connectivity,
      );

      await local.save(makeRecord('r1'));
      await local.save(makeRecord('r2'));

      await syncService.processQueue();

      expect(remote.submittedPayloads, hasLength(2));
      final remaining = await local.getPending();
      expect(remaining, isEmpty);
    });

    test('marks failed records and retries on next cycle', () async {
      final remote = MockTriageRemoteDataSource(
        delay: Duration.zero,
        failureRate: 1.0,
        random: Random(0),
      );
      syncService = SyncService(
        localDataSource: local,
        remoteDataSource: remote,
        connectivityService: connectivity,
      );

      await local.save(makeRecord('fail-1'));
      await syncService.processQueue();

      final failed = await local.getById('fail-1');
      expect(failed?.syncState, SyncState.failed);
      expect(failed?.retryCount, 1);
    });

    test('does not process when offline', () async {
      connectivity.setConnected(false);
      final remote = MockTriageRemoteDataSource(
        delay: Duration.zero,
        failureRate: 0,
      );
      syncService = SyncService(
        localDataSource: local,
        remoteDataSource: remote,
        connectivityService: connectivity,
      );

      await local.save(makeRecord('offline-1'));
      await syncService.processQueue();

      expect(remote.submittedPayloads, isEmpty);
      final pending = await local.getPending();
      expect(pending, hasLength(1));
    });

    test('auto-syncs when connectivity is restored', () async {
      connectivity.setConnected(false);
      final remote = MockTriageRemoteDataSource(
        delay: Duration.zero,
        failureRate: 0,
      );
      syncService = SyncService(
        localDataSource: local,
        remoteDataSource: remote,
        connectivityService: connectivity,
      );

      await local.save(makeRecord('auto-1'));
      syncService.start();

      connectivity.setConnected(true);
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(remote.submittedPayloads, hasLength(1));
    });
  });

  group('MockTriageRemoteDataSource', () {
    test('introduces delay before responding', () async {
      final remote = MockTriageRemoteDataSource(
        delay: const Duration(milliseconds: 100),
        failureRate: 0,
      );
      final record = TriageRecord.create(
        id: '1',
        patientName: 'Test',
        conditionDescription: 'Testing delay',
        priorityLevel: 3,
        status: TriageStatus.pending,
      );

      final stopwatch = Stopwatch()..start();
      await remote.submitTriage(record);
      stopwatch.stop();

      expect(stopwatch.elapsedMilliseconds, greaterThanOrEqualTo(90));
    });

    test('throws TriageApiException on simulated failure', () async {
      final remote = MockTriageRemoteDataSource(
        delay: Duration.zero,
        failureRate: 1.0,
        random: Random(0),
      );
      final record = TriageRecord.create(
        id: '1',
        patientName: 'Test',
        conditionDescription: 'Testing failure',
        priorityLevel: 3,
        status: TriageStatus.pending,
      );

      expect(
        () => remote.submitTriage(record),
        throwsA(isA<TriageApiException>()),
      );
    });
  });
}
