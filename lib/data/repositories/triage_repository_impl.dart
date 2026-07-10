import 'dart:async';

import 'package:uuid/uuid.dart';

import '../../domain/models/submission_result.dart';
import '../../domain/models/triage_record.dart';
import '../../domain/models/triage_status.dart';
import '../../domain/repositories/triage_local_data_source.dart';
import '../../domain/repositories/triage_repository.dart';
import '../../domain/services/connectivity_service.dart';
import '../services/sync_service.dart';

class TriageRepositoryImpl implements TriageRepository {
  TriageRepositoryImpl({
    required TriageLocalDataSource localDataSource,
    required ConnectivityService connectivityService,
    required SyncService syncService,
    Uuid? uuid,
  })  : _local = localDataSource,
        _connectivity = connectivityService,
        _syncService = syncService,
        _uuid = uuid ?? const Uuid();

  final TriageLocalDataSource _local;
  final ConnectivityService _connectivity;
  final SyncService _syncService;
  final Uuid _uuid;

  @override
  Future<SubmissionResult> submitTriage({
    required String patientName,
    required String conditionDescription,
    required int priorityLevel,
    required TriageStatus status,
  }) async {
    final record = TriageRecord.create(
      id: _uuid.v4(),
      patientName: patientName,
      conditionDescription: conditionDescription,
      priorityLevel: priorityLevel,
      status: status,
    );

    await _local.save(record);

    final online = await _connectivity.isConnected;
    if (online) {
      unawaited(_syncService.processQueue());
      return const SubmissionResult(
        outcome: SubmissionOutcome.savedAndSynced,
      );
    }

    return const SubmissionResult(
      outcome: SubmissionOutcome.savedOffline,
    );
  }

  @override
  Future<List<TriageRecord>> getPendingRecords() => _local.getPending();

  @override
  Future<List<TriageRecord>> getAllRecords() => _local.getAll();

  @override
  Future<int> getPendingCount() async {
    final pending = await _local.getPending();
    return pending.length;
  }

  @override
  Stream<List<TriageRecord>> watchAllRecords() => _local.watchAll();
}
