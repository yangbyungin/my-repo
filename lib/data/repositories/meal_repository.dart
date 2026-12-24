import 'package:sqflite/sqflite.dart';

import '../../core/utils/date_time.dart';
import '../models/models.dart';

class MealRepository {
  MealRepository(this._db);

  final Database _db;

  Future<List<Meal>> listRecent({int limit = 100}) async {
    final rows = await _db.query(
      'meals',
      orderBy: 'eaten_at DESC',
      limit: limit,
    );
    final meals = <Meal>[];
    for (final row in rows) {
      meals.add(await _fromRow(row));
    }
    return meals;
  }

  Future<List<MealItem>> itemsOn(DateTime day) async {
    final start = AppDateTime.startOfDay(day).toIso8601String();
    final end = AppDateTime.endOfDay(day).toIso8601String();
    final rows = await _db.rawQuery(
      '''
      SELECT meal_items.*
      FROM meal_items
      INNER JOIN meals ON meals.id = meal_items.meal_id
      WHERE meals.eaten_at >= ? AND meals.eaten_at <= ?
      ORDER BY meals.eaten_at ASC, meal_items.sort_order ASC
      ''',
      [start, end],
    );
    return rows.map(_itemFromRow).toList();
  }

  Future<Meal?> getById(int id) async {
    final rows = await _db.query('meals', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return _fromRow(rows.first);
  }

  Future<int> save(Meal meal) async {
    final now = AppDateTime.nowIso();
    return _db.transaction((txn) async {
      late final int mealId;
      if (meal.id == null) {
        mealId = await txn.insert('meals', {
          'eaten_at': meal.eatenAt.toIso8601String(),
          'source': meal.source,
          'image_path': meal.imagePath,
          'gemini_raw_json': meal.geminiRawJson,
          'note': meal.note,
          'created_at': now,
          'updated_at': now,
        });
      } else {
        mealId = meal.id!;
        await txn.update(
          'meals',
          {
            'eaten_at': meal.eatenAt.toIso8601String(),
            'source': meal.source,
            'image_path': meal.imagePath,
            'gemini_raw_json': meal.geminiRawJson,
            'note': meal.note,
            'updated_at': now,
          },
          where: 'id = ?',
          whereArgs: [mealId],
        );
        await txn.delete('meal_items', where: 'meal_id = ?', whereArgs: [mealId]);
      }
      for (var i = 0; i < meal.items.length; i++) {
        final item = meal.items[i];
        await txn.insert('meal_items', {
          'meal_id': mealId,
          'menu_name': item.menuName,
          'kcal': item.kcal,
          'net_carb_g': item.netCarbG,
          'protein_g': item.proteinG,
          'fat_g': item.fatG,
          'sugar_g': item.sugarG,
          'sodium_mg': item.sodiumMg,
          'sort_order': i,
          'user_edited': item.userEdited ? 1 : 0,
        });
      }
      return mealId;
    });
  }

  Future<void> delete(int id) async {
    await _db.delete('meal_items', where: 'meal_id = ?', whereArgs: [id]);
    await _db.delete('meals', where: 'id = ?', whereArgs: [id]);
  }

  Future<Meal> _fromRow(Map<String, Object?> row) async {
    final id = row['id'] as int;
    final itemRows = await _db.query(
      'meal_items',
      where: 'meal_id = ?',
      whereArgs: [id],
      orderBy: 'sort_order ASC',
    );
    return Meal(
      id: id,
      eatenAt: DateTime.parse(row['eaten_at'] as String),
      source: row['source'] as String,
      imagePath: row['image_path'] as String?,
      geminiRawJson: row['gemini_raw_json'] as String?,
      note: row['note'] as String?,
      items: itemRows.map(_itemFromRow).toList(),
    );
  }

  MealItem _itemFromRow(Map<String, Object?> row) {
    return MealItem(
      id: row['id'] as int?,
      mealId: row['meal_id'] as int?,
      menuName: row['menu_name'] as String,
      kcal: (row['kcal'] as num?)?.toDouble(),
      netCarbG: (row['net_carb_g'] as num?)?.toDouble(),
      proteinG: (row['protein_g'] as num?)?.toDouble(),
      fatG: (row['fat_g'] as num?)?.toDouble(),
      sugarG: (row['sugar_g'] as num?)?.toDouble(),
      sodiumMg: (row['sodium_mg'] as num?)?.toDouble(),
      sortOrder: row['sort_order'] as int? ?? 0,
      userEdited: (row['user_edited'] as int? ?? 0) == 1,
    );
  }
}
