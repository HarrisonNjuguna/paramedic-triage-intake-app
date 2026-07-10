import '../models/triage_record.dart';

abstract class TriageLocalDataSource {
  Future<void> save(TriageRecord record);

  Future<void> update(TriageRecord record);

  Future<void> delete(String id);

  Future<List<TriageRecord>> getAll();

  Future<List<TriageRecord>> getPending();

  Future<TriageRecord?> getById(String id);

  Stream<List<TriageRecord>> watchAll();
}
