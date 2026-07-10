import 'dart:async';

import '../../domain/models/sync_state.dart';
import '../../domain/repositories/triage_local_data_source.dart';
import '../../domain/repositories/triage_remote_data_source.dart';
import '../../domain/services/connectivity_service.dart';

enum SyncWorkerState {
  idle,
  syncing,
  synced,
  partialFailure,
}

class SyncStatusUpdate {
  const SyncStatusUpdate({
    required this.state,
    this.syncedCount = 0,
    this.pendingCount = 0,
  });

  final SyncWorkerState state;
  final int syncedCount;
  final int pendingCount;
}

/// Background worker that drains the local outbox when connectivity is available.
class SyncService {
  SyncService({
    required TriageLocalDataSource localDataSource,
    required TriageRemoteDataSource remoteDataSource,
    required ConnectivityService connectivityService,
  })  : _local = localDataSource,
        _remote = remoteDataSource,
        _connectivity = connectivityService;

  final TriageLocalDataSource _local;
  final TriageRemoteDataSource _remote;
  final ConnectivityService _connectivity;

  StreamSubscription<bool>? _connectivitySubscription;
  bool _isProcessing = false;

  final _syncStateController = StreamController<SyncStatusUpdate>.broadcast();

  Stream<SyncStatusUpdate> get onStateChanged => _syncStateController.stream;

  void start() {
    _connectivitySubscription ??=
        _connectivity.onConnectivityChanged.listen((isOnline) {
      if (isOnline) {
        unawaited(processQueue());
      }
    });

    unawaited(processQueue());
  }

  Future<void> onAppResumed() async {
    if (await _connectivity.isConnected) {
      await processQueue();
    }
  }

  Future<void> processQueue() async {
    if (_isProcessing) return;
    if (!await _connectivity.isConnected) return;

    _isProcessing = true;
    _emit(const SyncStatusUpdate(state: SyncWorkerState.syncing));

    try {
      final pending = await _local.getPending();
      var syncedCount = 0;

      for (final record in pending) {
        final syncing = record.copyWith(syncState: SyncState.syncing);
        await _local.update(syncing);

        try {
          await _remote.submitTriage(syncing);
          await _local.update(syncing.copyWith(syncState: SyncState.synced));
          syncedCount++;
        } on TriageApiException {
          await _local.update(
            syncing.copyWith(
              syncState: SyncState.failed,
              retryCount: syncing.retryCount + 1,
            ),
          );
        }
      }

      final remaining = await _local.getPending();
      if (remaining.isEmpty) {
        _emit(SyncStatusUpdate(
          state: SyncWorkerState.synced,
          syncedCount: syncedCount,
        ));
      } else {
        _emit(SyncStatusUpdate(
          state: SyncWorkerState.partialFailure,
          syncedCount: syncedCount,
          pendingCount: remaining.length,
        ));
      }
    } finally {
      _isProcessing = false;
      _emit(const SyncStatusUpdate(state: SyncWorkerState.idle));
    }
  }

  void dispose() {
    _connectivitySubscription?.cancel();
    _syncStateController.close();
  }

  void _emit(SyncStatusUpdate update) {
    if (!_syncStateController.isClosed) {
      _syncStateController.add(update);
    }
  }
}
