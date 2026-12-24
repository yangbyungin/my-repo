import 'package:sqflite/sqflite.dart';

import '../../core/utils/date_time.dart';
import '../models/models.dart';
import 'inbody_repository.dart';

class EyeBodyRepository {
  EyeBodyRepository(this._db, this._inbody);

  final Database _db;
  final InbodyRepository _inbody;

  Future<List<EyeBodyEntry>> list() async {
    final rows =
        await _db.query('eye_body_entries', orderBy: 'recorded_on DESC');
    final entries = <EyeBodyEntry>[];
    for (final row in rows) {
      entries.add(await _fromRow(row));
    }
    return entries;
  }

  Future<EyeBodyEntry?> getByDate(String recordedOn) async {
    final rows = await _db.query(
      'eye_body_entries',
      where: 'recorded_on = ?',
      whereArgs: [recordedOn],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return _fromRow(rows.first);
  }

  Future<int> save(EyeBodyEntry entry) async {
    final now = AppDateTime.nowIso();
    final existing = await getByDate(entry.recordedOn);
    final values = {
      'recorded_on': entry.recordedOn,
      'front_image_path': entry.frontImagePath,
      'side_image_path': entry.sideImagePath,
      'inbody_record_id': entry.inbodyRecordId,
      'weight_kg': entry.weightKg,
      'note': entry.note,
      'updated_at': now,
    };
    if (existing == null) {
      values['created_at'] = now;
      return _db.insert('eye_body_entries', values);
    }
    await _db.update(
      'eye_body_entries',
      values,
      where: 'id = ?',
      whereArgs: [existing.id],
    );
    return existing.id!;
  }

  Future<void> delete(int id) {
    return _db.delete('eye_body_entries', where: 'id = ?', whereArgs: [id]);
  }

  Future<EyeBodyEntry> _fromRow(Map<String, Object?> row) async {
    final recordedOn = row['recorded_on'] as String;
    final storedId = row['inbody_record_id'] as int?;
    final latest = await _inbody.latestOn(recordedOn);
    final linked = latest ??
        (storedId == null ? null : await _inbody.getById(storedId));
    return EyeBodyEntry(
      id: row['id'] as int,
      recordedOn: recordedOn,
      frontImagePath: row['front_image_path'] as String?,
      sideImagePath: row['side_image_path'] as String?,
      inbodyRecordId: linked?.id ?? storedId,
      weightKg: (row['weight_kg'] as num?)?.toDouble(),
      note: row['note'] as String?,
      inbody: linked,
    );
  }
}
