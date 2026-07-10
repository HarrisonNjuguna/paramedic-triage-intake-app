import '../models/triage_record.dart';
import '../models/triage_status.dart';
import '../models/submission_result.dart';

abstract class TriageRepository {
  Future<SubmissionResult> submitTriage({
    required String patientName,
    required String conditionDescription,
    required int priorityLevel,
    required TriageStatus status,
  });

  Future<List<TriageRecord>> getPendingRecords();

  Future<List<TriageRecord>> getAllRecords();

  Future<int> getPendingCount();

  Stream<List<TriageRecord>> watchAllRecords();
}
