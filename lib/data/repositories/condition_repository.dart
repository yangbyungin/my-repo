import 'package:sqflite/sqflite.dart';

import '../../core/utils/date_time.dart';
import '../models/models.dart';

class ConditionRepository {
  ConditionRepository(this._db);

  final Database _db;

  Future<List<ConditionLog>> list() async {
    final rows = await _db.query('condition_logs', orderBy: 'logged_at DESC');
    return rows.map(_fromRow).toList();
  }

  Future<int> insert(ConditionLog log) {
    return _db.insert('condition_logs', {
      'logged_at': log.loggedAt.toIso8601String(),
      'bloating': _boolToInt(log.bloating),
      'gas': _boolToInt(log.gas),
      'bowel_movement': _boolToInt(log.bowelMovement),
      'note': log.note,
      'created_at': AppDateTime.nowIso(),
    });
  }

  Future<void> delete(int id) {
    return _db.delete('condition_logs', where: 'id = ?', whereArgs: [id]);
  }

  int? _boolToInt(bool? value) {
    if (value == null) return null;
    return value ? 1 : 0;
  }

  bool? _intToBool(Object? value) {
    if (value == null) return null;
    return (value as int) == 1;
  }

  ConditionLog _fromRow(Map<String, Object?> row) {
    return ConditionLog(
      id: row['id'] as int,
      loggedAt: DateTime.parse(row['logged_at'] as String),
      bloating: _intToBool(row['bloating']),
      gas: _intToBool(row['gas']),
      bowelMovement: _intToBool(row['bowel_movement']),
      note: row['note'] as String?,
    );
  }
}
