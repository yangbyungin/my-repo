import 'package:sqflite/sqflite.dart';

import '../../core/utils/date_time.dart';
import '../models/models.dart';

class SupplementRepository {
  SupplementRepository(this._db);

  final Database _db;

  Future<List<Supplement>> listActive() async {
    final rows = await _db.query(
      'supplements',
      where: 'is_active = 1',
      orderBy: 'sort_order ASC, id ASC',
    );
    return rows.map(_supplementFromRow).toList();
  }

  Future<List<Supplement>> listAll() async {
    final rows =
        await _db.query('supplements', orderBy: 'sort_order ASC, id ASC');
    return rows.map(_supplementFromRow).toList();
  }

  Future<int> saveSupplement(Supplement item) async {
    final now = AppDateTime.nowIso();
    final values = {
      'name': item.name,
      'dose_text': item.doseText,
      'is_active': item.isActive ? 1 : 0,
      'sort_order': item.sortOrder,
      'updated_at': now,
    };
    if (item.id == null) {
      values['created_at'] = now;
      return _db.insert('supplements', values);
    }
    await _db.update(
      'supplements',
      values,
      where: 'id = ?',
      whereArgs: [item.id],
    );
    return item.id!;
  }

  Future<void> deleteSupplement(int id) async {
    await _db.delete(
      'supplement_checks',
      where: 'supplement_id = ?',
      whereArgs: [id],
    );
    await _db.delete('supplements', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<SupplementTimeSlot>> listSlots() async {
    final rows = await _db.query(
      'supplement_time_slots',
      orderBy: 'sort_order ASC, id ASC',
    );
    return rows.map(_slotFromRow).toList();
  }

  Future<int> saveSlot(SupplementTimeSlot slot) async {
    if (slot.id == null) {
      return _db.insert('supplement_time_slots', {
        'label': slot.label,
        'sort_order': slot.sortOrder,
        'created_at': AppDateTime.nowIso(),
      });
    }
    await _db.update(
      'supplement_time_slots',
      {
        'label': slot.label,
        'sort_order': slot.sortOrder,
      },
      where: 'id = ?',
      whereArgs: [slot.id],
    );
    return slot.id!;
  }

  Future<void> deleteSlot(int id) async {
    await _db.delete(
      'supplement_checks',
      where: 'time_slot_id = ?',
      whereArgs: [id],
    );
    await _db.delete('supplement_time_slots', where: 'id = ?', whereArgs: [id]);
  }

  Future<Map<String, bool>> checksOn(String dayKey) async {
    final rows = await _db.query(
      'supplement_checks',
      where: 'checked_on = ?',
      whereArgs: [dayKey],
    );
    return {
      for (final row in rows)
        '${row['supplement_id']}:${row['time_slot_id']}':
            (row['taken'] as int) == 1,
    };
  }

  Future<void> setTaken({
    required int supplementId,
    required int timeSlotId,
    required String dayKey,
    required bool taken,
  }) async {
    await _db.insert(
      'supplement_checks',
      {
        'supplement_id': supplementId,
        'time_slot_id': timeSlotId,
        'checked_on': dayKey,
        'taken': taken ? 1 : 0,
        'checked_at': AppDateTime.nowIso(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Supplement _supplementFromRow(Map<String, Object?> row) {
    return Supplement(
      id: row['id'] as int,
      name: row['name'] as String,
      doseText: row['dose_text'] as String?,
      isActive: (row['is_active'] as int) == 1,
      sortOrder: row['sort_order'] as int,
    );
  }

  SupplementTimeSlot _slotFromRow(Map<String, Object?> row) {
    return SupplementTimeSlot(
      id: row['id'] as int,
      label: row['label'] as String,
      sortOrder: row['sort_order'] as int,
    );
  }
}
