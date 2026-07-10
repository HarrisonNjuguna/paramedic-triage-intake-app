import '../models/triage_record.dart';

abstract class TriageRemoteDataSource {
  Future<void> submitTriage(TriageRecord record);
}

class TriageApiException implements Exception {
  TriageApiException(this.message);

  final String message;

  @override
  String toString() => 'TriageApiException: $message';
}
