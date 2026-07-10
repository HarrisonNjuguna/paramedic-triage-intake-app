import 'dart:async';
import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/models/triage_record.dart';
import '../../domain/repositories/triage_local_data_source.dart';

class HiveTriageLocalDataSource implements TriageLocalDataSource {
  HiveTriageLocalDataSource(this._box);

  final Box<String> _box;

  static Future<HiveTriageLocalDataSource> create() async {
    await Hive.initFlutter();
    final box = await Hive.openBox<String>(AppConstants.triageBoxName);
    return HiveTriageLocalDataSource(box);
  }

  @override
  Future<void> save(TriageRecord record) async {
    await _box.put(record.id, _encode(record));
  }

  @override
  Future<void> update(TriageRecord record) async {
    await _box.put(record.id, _encode(record));
  }

  @override
  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  @override
  Future<List<TriageRecord>> getAll() async {
    return _box.values.map(_decode).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<List<TriageRecord>> getPending() async {
    final all = await getAll();
    return all.where((record) => record.needsSync).toList();
  }

  @override
  Future<TriageRecord?> getById(String id) async {
    final raw = _box.get(id);
    if (raw == null) return null;
    return _decode(raw);
  }

  @override
  Stream<List<TriageRecord>> watchAll() {
    return _box.watch().asyncMap((_) => getAll());
  }

  String _encode(TriageRecord record) => jsonEncode(record.toJson());

  TriageRecord _decode(String raw) =>
      TriageRecord.fromJson(jsonDecode(raw) as Map<String, dynamic>);
}
