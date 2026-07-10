import 'dart:async';
import 'dart:math';

import '../../core/constants/app_constants.dart';
import '../../domain/models/triage_record.dart';
import '../../domain/repositories/triage_remote_data_source.dart';

/// Simulates POST /api/v1/triage with artificial latency and random failures.
class MockTriageRemoteDataSource implements TriageRemoteDataSource {
  MockTriageRemoteDataSource({
    this.delay = AppConstants.mockApiDelay,
    this.failureRate = AppConstants.mockApiFailureRate,
    Random? random,
  }) : _random = random ?? Random();

  final Duration delay;
  final double failureRate;
  final Random _random;

  final List<Map<String, dynamic>> submittedPayloads = [];

  @override
  Future<void> submitTriage(TriageRecord record) async {
    await Future<void>.delayed(delay);

    if (_random.nextDouble() < failureRate) {
      throw TriageApiException('Simulated network failure for ${record.id}');
    }

    submittedPayloads.add(record.toApiPayload());
  }
}
