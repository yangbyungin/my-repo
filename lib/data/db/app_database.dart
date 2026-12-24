import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../../core/constants/nutrition_defaults.dart';
import '../../core/utils/date_time.dart';
import 'schema.dart';

class AppDatabase {
  AppDatabase._(this.db);

  final Database db;

  static Future<AppDatabase> open({
    String? path,
    DatabaseFactory? factory,
  }) async {
    final dbFactory = factory ?? databaseFactory;
    final dbPath = path ??
        p.join((await getApplicationDocumentsDirectory()).path, 'maunyi.db');
    final database = await dbFactory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: AppSchema.version,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: (db, version) async {
          for (final statement in AppSchema.createStatements) {
            await db.execute(statement);
          }
          await _seed(db);
        },
      ),
    );
    return AppDatabase._(database);
  }

  static Future<void> _seed(Database db) async {
    final now = AppDateTime.nowIso();
    await db.insert('app_settings', {
      'id': 1,
      'gemini_api_key': null,
      'gemini_model': null,
      'created_at': now,
      'updated_at': now,
    });
    await db.insert('nutrition_goals', {
      'id': 1,
      'kcal': NutritionDefaults.kcal,
      'net_carb_g': NutritionDefaults.netCarbG,
      'protein_g': NutritionDefaults.proteinG,
      'fat_g': NutritionDefaults.fatG,
      'sugar_g': null,
      'sodium_mg': null,
      'updated_at': now,
    });
  }

  Future<void> close() => db.close();
}
