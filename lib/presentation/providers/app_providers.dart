import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/remote/mock_triage_remote_data_source.dart';
import '../../data/repositories/triage_repository_impl.dart';
import '../../data/services/connectivity_service_impl.dart';
import '../../data/services/sync_service.dart';
import '../../domain/models/submission_result.dart';
import '../../domain/models/triage_record.dart';
import '../../domain/models/triage_status.dart';
import '../../domain/repositories/triage_local_data_source.dart';
import '../../domain/repositories/triage_remote_data_source.dart';
import '../../domain/repositories/triage_repository.dart';
import '../../domain/services/connectivity_service.dart';

final connectivityServiceProvider = Provider<ConnectivityService>((ref) {
  return ConnectivityServiceImpl();
});

final triageLocalDataSourceProvider =
    Provider<TriageLocalDataSource>((ref) => throw UnimplementedError());

final triageRemoteDataSourceProvider = Provider<TriageRemoteDataSource>((ref) {
  return MockTriageRemoteDataSource();
});

final syncServiceProvider = Provider<SyncService>((ref) {
  final service = SyncService(
    localDataSource: ref.watch(triageLocalDataSourceProvider),
    remoteDataSource: ref.watch(triageRemoteDataSourceProvider),
    connectivityService: ref.watch(connectivityServiceProvider),
  );
  ref.onDispose(service.dispose);
  return service;
});

final triageRepositoryProvider = Provider<TriageRepository>((ref) {
  return TriageRepositoryImpl(
    localDataSource: ref.watch(triageLocalDataSourceProvider),
    connectivityService: ref.watch(connectivityServiceProvider),
    syncService: ref.watch(syncServiceProvider),
  );
});

final isOnlineProvider = StreamProvider<bool>((ref) {
  return ref.watch(connectivityServiceProvider).onConnectivityChanged;
});

final pendingRecordsProvider = StreamProvider<List<TriageRecord>>((ref) {
  return ref.watch(triageRepositoryProvider).watchAllRecords().map(
        (records) => records.where((r) => r.needsSync).toList(),
      );
});

final allRecordsProvider = StreamProvider<List<TriageRecord>>((ref) {
  return ref.watch(triageRepositoryProvider).watchAllRecords();
});

class TriageFormNotifier extends StateNotifier<AsyncValue<void>> {
  TriageFormNotifier(this._repository) : super(const AsyncData(null));

  final TriageRepository _repository;

  Future<String?> submit({
    required String patientName,
    required String conditionDescription,
    required int priorityLevel,
    required TriageStatus status,
  }) async {
    state = const AsyncLoading();

    try {
      final result = await _repository.submitTriage(
        patientName: patientName,
        conditionDescription: conditionDescription,
        priorityLevel: priorityLevel,
        status: status,
      );

      state = const AsyncData(null);

      return switch (result.outcome) {
        SubmissionOutcome.savedOffline =>
          'Saved locally — will sync when connection is restored',
        SubmissionOutcome.savedAndSynced =>
          'Triage logged — syncing to server in background',
      };
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      return 'Failed to save triage record. Please retry.';
    }
  }

  void reset() {
    state = const AsyncData(null);
  }
}

final triageFormProvider =
    StateNotifierProvider<TriageFormNotifier, AsyncValue<void>>((ref) {
  return TriageFormNotifier(ref.watch(triageRepositoryProvider));
});
