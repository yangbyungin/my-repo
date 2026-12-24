import 'package:sqflite/sqflite.dart';

import '../../core/constants/nutrition_defaults.dart';
import '../../core/utils/date_time.dart';
import '../models/models.dart';

class NutritionGoalRepository {
  NutritionGoalRepository(this._db);

  final Database _db;

  Future<NutritionGoals> get() async {
    final rows = await _db.query('nutrition_goals', where: 'id = 1', limit: 1);
    if (rows.isEmpty) {
      return NutritionGoals(
        kcal: NutritionDefaults.kcal,
        netCarbG: NutritionDefaults.netCarbG,
        proteinG: NutritionDefaults.proteinG,
        fatG: NutritionDefaults.fatG,
      );
    }
    final row = rows.first;
    return NutritionGoals(
      kcal: (row['kcal'] as num).toDouble(),
      netCarbG: (row['net_carb_g'] as num).toDouble(),
      proteinG: (row['protein_g'] as num).toDouble(),
      fatG: (row['fat_g'] as num).toDouble(),
      sugarG: (row['sugar_g'] as num?)?.toDouble(),
      sodiumMg: (row['sodium_mg'] as num?)?.toDouble(),
    );
  }

  Future<void> save(NutritionGoals goals) async {
    await _db.update(
      'nutrition_goals',
      {
        'kcal': goals.kcal,
        'net_carb_g': goals.netCarbG,
        'protein_g': goals.proteinG,
        'fat_g': goals.fatG,
        'updated_at': AppDateTime.nowIso(),
      },
      where: 'id = 1',
    );
  }
}
