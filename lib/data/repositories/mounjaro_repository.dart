import 'package:sqflite/sqflite.dart';

import '../../core/utils/date_time.dart';
import '../models/models.dart';

class MounjaroRepository {
  MounjaroRepository(this._db);

  final Database _db;

  Future<List<MounjaroDose>> list() async {
    final rows = await _db.query('mounjaro_doses', orderBy: 'dosed_at DESC');
    return rows.map(_fromRow).toList();
  }

  Future<MounjaroDose?> latest([DateTime? now]) async {
    final cutoff = (now ?? DateTime.now()).toIso8601String();
    final rows = await _db.query(
      'mounjaro_doses',
      where: 'dosed_at <= ?',
      whereArgs: [cutoff],
      orderBy: 'dosed_at DESC',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return _fromRow(rows.first);
  }

  Future<int> insert(MounjaroDose dose) {
    return _db.insert('mounjaro_doses', {
      'dosed_at': dose.dosedAt.toIso8601String(),
      'site': dose.site,
      'dose_amount': dose.doseAmount,
      'dose_unit': dose.doseUnit,
      'note': dose.note,
      'created_at': AppDateTime.nowIso(),
    });
  }

  Future<void> delete(int id) {
    return _db.delete('mounjaro_doses', where: 'id = ?', whereArgs: [id]);
  }

  MounjaroDose _fromRow(Map<String, Object?> row) {
    return MounjaroDose(
      id: row['id'] as int,
      dosedAt: DateTime.parse(row['dosed_at'] as String),
      site: row['site'] as String?,
      doseAmount: (row['dose_amount'] as num?)?.toDouble(),
      doseUnit: row['dose_unit'] as String?,
      note: row['note'] as String?,
    );
  }
}
