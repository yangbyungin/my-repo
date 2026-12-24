import 'package:flutter/widgets.dart';

import 'data/db/app_database.dart';
import 'data/files/local_file_store.dart';
import 'data/repositories/condition_repository.dart';
import 'data/repositories/eye_body_repository.dart';
import 'data/repositories/inbody_repository.dart';
import 'data/repositories/meal_repository.dart';
import 'data/repositories/mounjaro_repository.dart';
import 'data/repositories/nutrition_goal_repository.dart';
import 'data/repositories/settings_repository.dart';
import 'data/repositories/supplement_repository.dart';
import 'domain/health/health_connect_unavailable.dart';
import 'domain/services/daily_intake_service.dart';
import 'domain/services/mounjaro_timer_service.dart';
import 'gemini/gemini_client.dart';

class AppServices {
  AppServices({
    required this.database,
    required this.files,
    required this.settings,
    required this.goals,
    required this.meals,
    required this.mounjaro,
    required this.inbody,
    required this.eyeBody,
    required this.condition,
    required this.supplements,
    required this.intake,
    required this.mounjaroTimer,
    required this.gemini,
    required this.healthConnect,
  });

  final AppDatabase database;
  final LocalFileStore files;
  final SettingsRepository settings;
  final NutritionGoalRepository goals;
  final MealRepository meals;
  final MounjaroRepository mounjaro;
  final InbodyRepository inbody;
  final EyeBodyRepository eyeBody;
  final ConditionRepository condition;
  final SupplementRepository supplements;
  final DailyIntakeService intake;
  final MounjaroTimerService mounjaroTimer;
  final GeminiClient gemini;
  final HealthConnectUnavailable healthConnect;

  static Future<AppServices> create() async {
    final database = await AppDatabase.open();
    final db = database.db;
    final meals = MealRepository(db);
    final mounjaro = MounjaroRepository(db);
    final inbody = InbodyRepository(db);
    final settings = SettingsRepository(db);
    return AppServices(
      database: database,
      files: LocalFileStore(),
      settings: settings,
      goals: NutritionGoalRepository(db),
      meals: meals,
      mounjaro: mounjaro,
      inbody: inbody,
      eyeBody: EyeBodyRepository(db, inbody),
      condition: ConditionRepository(db),
      supplements: SupplementRepository(db),
      intake: DailyIntakeService(meals),
      mounjaroTimer: MounjaroTimerService(mounjaro),
      gemini: GeminiClient(settings: settings),
      healthConnect: const HealthConnectUnavailable(),
    );
  }
}

class AppScope extends InheritedWidget {
  const AppScope({
    super.key,
    required this.services,
    required this.refreshTick,
    required this.onRefresh,
    required super.child,
  });

  final AppServices services;
  final int refreshTick;
  final VoidCallback onRefresh;

  static AppServices of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope가 없습니다.');
    return scope!.services;
  }

  static VoidCallback refreshOf(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    return scope?.onRefresh ?? () {};
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) {
    return refreshTick != oldWidget.refreshTick;
  }
}
