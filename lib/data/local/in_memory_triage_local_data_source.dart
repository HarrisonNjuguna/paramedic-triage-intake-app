import 'dart:async';

import '../../domain/models/triage_record.dart';
import '../../domain/repositories/triage_local_data_source.dart';

/// In-memory implementation for unit testing without Hive.
class InMemoryTriageLocalDataSource implements TriageLocalDataSource {
  final Map<String, TriageRecord> _store = {};
  final _controller = StreamController<void>.broadcast();

  @override
  Future<void> save(TriageRecord record) async {
    _store[record.id] = record;
    _controller.add(null);
  }

  @override
  Future<void> update(TriageRecord record) async {
    _store[record.id] = record;
    _controller.add(null);
  }

  @override
  Future<void> delete(String id) async {
    _store.remove(id);
    _controller.add(null);
  }

  @override
  Future<List<TriageRecord>> getAll() async {
    return _store.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<List<TriageRecord>> getPending() async {
    final all = await getAll();
    return all.where((r) => r.needsSync).toList();
  }

  @override
  Future<TriageRecord?> getById(String id) async => _store[id];

  @override
  Stream<List<TriageRecord>> watchAll() {
    return _controller.stream.asyncMap((_) => getAll());
  }
}
