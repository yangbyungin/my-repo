import 'package:sqflite/sqflite.dart';

import '../../core/utils/date_time.dart';
import '../models/models.dart';

class InbodyRepository {
  InbodyRepository(this._db);

  final Database _db;

  Future<List<InbodyRecord>> list() async {
    final rows = await _db.query('inbody_records', orderBy: 'measured_at DESC');
    return rows.map(_fromRow).toList();
  }

  Future<InbodyRecord?> latestOn(String dayKey) async {
    final rows = await _db.query(
      'inbody_records',
      where: 'measured_at >= ? AND measured_at <= ?',
      whereArgs: ['${dayKey}T00:00:00.000', '${dayKey}T23:59:59.999'],
      orderBy: 'measured_at DESC',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return _fromRow(rows.first);
  }

  Future<InbodyRecord?> getById(int id) async {
    final rows =
        await _db.query('inbody_records', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return _fromRow(rows.first);
  }

  Future<int> save(InbodyRecord record) async {
    final now = AppDateTime.nowIso();
    final values = {
      'measured_at': record.measuredAt.toIso8601String(),
      'weight_kg': record.weightKg,
      'skeletal_muscle_kg': record.skeletalMuscleKg,
      'body_fat_percent': record.bodyFatPercent,
      'visceral_fat': record.visceralFat,
      'source': record.source,
      'image_path': record.imagePath,
      'gemini_raw_json': record.geminiRawJson,
      'note': record.note,
      'updated_at': now,
    };
    if (record.id == null) {
      values['created_at'] = now;
      return _db.insert('inbody_records', values);
    }
    await _db.update(
      'inbody_records',
      values,
      where: 'id = ?',
      whereArgs: [record.id],
    );
    return record.id!;
  }

  Future<void> delete(int id) async {
    await _db.transaction((txn) async {
      await txn.update(
        'eye_body_entries',
        {'inbody_record_id': null},
        where: 'inbody_record_id = ?',
        whereArgs: [id],
      );
      await txn.delete('inbody_records', where: 'id = ?', whereArgs: [id]);
    });
  }

  InbodyRecord _fromRow(Map<String, Object?> row) {
    return InbodyRecord(
      id: row['id'] as int,
      measuredAt: DateTime.parse(row['measured_at'] as String),
      weightKg: (row['weight_kg'] as num?)?.toDouble(),
      skeletalMuscleKg: (row['skeletal_muscle_kg'] as num?)?.toDouble(),
      bodyFatPercent: (row['body_fat_percent'] as num?)?.toDouble(),
      visceralFat: (row['visceral_fat'] as num?)?.toDouble(),
      source: row['source'] as String,
      imagePath: row['image_path'] as String?,
      geminiRawJson: row['gemini_raw_json'] as String?,
      note: row['note'] as String?,
    );
  }
}
