import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:maunyi/core/constants/nutrition_defaults.dart';
import 'package:maunyi/data/db/app_database.dart';
import 'package:maunyi/data/models/models.dart';
import 'package:maunyi/data/repositories/eye_body_repository.dart';
import 'package:maunyi/data/repositories/inbody_repository.dart';
import 'package:maunyi/data/repositories/meal_repository.dart';
import 'package:maunyi/data/repositories/mounjaro_repository.dart';
import 'package:maunyi/data/repositories/nutrition_goal_repository.dart';
import 'package:maunyi/data/repositories/settings_repository.dart';
import 'package:maunyi/domain/health/health_connect_unavailable.dart';
import 'package:maunyi/domain/services/daily_intake_service.dart';
import 'package:maunyi/domain/services/gemini_inbody_parser.dart';
import 'package:maunyi/domain/services/gemini_meal_parser.dart';
import 'package:maunyi/domain/services/mounjaro_timer_service.dart';
import 'package:maunyi/gemini/gemini_client.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late Directory tempDir;
  late AppDatabase database;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('maunyi_test_');
    database = await AppDatabase.open(
      path: '${tempDir.path}/test.db',
      factory: databaseFactoryFfi,
    );
  });

  tearDown(() async {
    await database.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('첫 실행 시 계획서 영양 목표만 시드한다', () async {
    final goals = await NutritionGoalRepository(database.db).get();
    expect(goals.kcal, NutritionDefaults.kcal);
    expect(goals.netCarbG, NutritionDefaults.netCarbG);
    expect(goals.proteinG, NutritionDefaults.proteinG);
    expect(goals.fatG, NutritionDefaults.fatG);

    final settings = await SettingsRepository(database.db).get();
    expect(settings.geminiApiKey, isNull);
    expect(settings.hasGeminiKey, isFalse);

    final supplements = await database.db.query('supplements');
    final slots = await database.db.query('supplement_time_slots');
    final doses = await database.db.query('mounjaro_doses');
    expect(supplements, isEmpty);
    expect(slots, isEmpty);
    expect(doses, isEmpty);
  });

  test('오늘 섭취 합계를 목표 네 항목으로 더한다', () {
    final service = DailyIntakeService(MealRepository(database.db));
    final total = service.sum([
      MealItem(menuName: 'a', kcal: 100, netCarbG: 10, proteinG: 20, fatG: 5),
      MealItem(menuName: 'b', kcal: 50, netCarbG: 4, proteinG: 8, fatG: 2),
    ]);
    expect(total.kcal, 150);
    expect(total.netCarbG, 14);
    expect(total.proteinG, 28);
    expect(total.fatG, 7);
  });

  test('마운자로 기록이 없으면 가상 투약을 만들지 않는다', () async {
    final timer = MounjaroTimerService(MounjaroRepository(database.db));
    final state = await timer.current(DateTime(2026, 12, 24, 12));
    expect(state.hasRecord, isFalse);
    expect(state.dose, isNull);
  });

  test('미래 투약은 홈 타이머의 마지막 기록으로 쓰지 않는다', () async {
    final repo = MounjaroRepository(database.db);
    await repo.insert(MounjaroDose(dosedAt: DateTime(2026, 12, 24, 8)));
    await repo.insert(MounjaroDose(dosedAt: DateTime(2026, 12, 25, 8)));
    final latest = await repo.latest(DateTime(2026, 12, 24, 12));
    expect(latest, isNotNull);
    expect(latest!.dosedAt, DateTime(2026, 12, 24, 8));
  });

  test('연결된 인바디를 삭제해도 눈바디 기록은 남는다', () async {
    final inbody = InbodyRepository(database.db);
    final eyeBody = EyeBodyRepository(database.db, inbody);
    final inbodyId = await inbody.save(
      InbodyRecord(
        measuredAt: DateTime(2026, 12, 24, 8),
        weightKg: 70.25,
        source: 'manual',
      ),
    );
    await eyeBody.save(
      EyeBodyEntry(
        recordedOn: '2026-12-24',
        inbodyRecordId: inbodyId,
        weightKg: 70.25,
      ),
    );
    await inbody.delete(inbodyId);
    final entry = await eyeBody.getByDate('2026-12-24');
    expect(entry, isNotNull);
    expect(entry!.inbodyRecordId, isNull);
    expect(await inbody.getById(inbodyId), isNull);
  });

  test('투약 후 24~72시간이면 피크 뱃지를 켠다', () {
    final timer = MounjaroTimerService(MounjaroRepository(database.db));
    final dose = MounjaroDose(dosedAt: DateTime(2026, 12, 23, 12));
    final peak = timer.fromDose(dose, DateTime(2026, 12, 24, 18));
    expect(peak.hasRecord, isTrue);
    expect(peak.inPeakWindow, isTrue);
    final before = timer.fromDose(dose, DateTime(2026, 12, 23, 20));
    expect(before.inPeakWindow, isFalse);
  });

  test('식단 JSON을 파싱한다', () {
    final result = GeminiMealParser().parse('''
```json
{"items":[{"menu_name":"비빔밥","kcal":650,"net_carb_g":70,"protein_g":22,"fat_g":18,"sugar_g":8,"sodium_mg":900}]}
```
''');
    expect(result.items, hasLength(1));
    expect(result.items.first.menuName, '비빔밥');
    expect(result.items.first.kcal, 650);
  });

  test('인바디 JSON을 파싱한다', () {
    final result = GeminiInbodyParser().parse(
      '{"weight_kg":70.2,"skeletal_muscle_kg":28.1,"body_fat_percent":24.5,"visceral_fat":8}',
    );
    expect(result.weightKg, 70.2);
    expect(result.skeletalMuscleKg, 28.1);
    expect(result.bodyFatPercent, 24.5);
    expect(result.visceralFat, 8);
  });

  test('Gemini 키가 없으면 호출하지 않는다', () async {
    final client = GeminiClient(settings: SettingsRepository(database.db));
    expect(await client.canCall(), isFalse);
    expect(
      () => client.analyzeMeal('missing.jpg'),
      throwsA(isA<Exception>()),
    );
  });

  test('Health Connect 스텁은 항상 미연동이다', () async {
    const reader = HealthConnectUnavailable();
    expect(await reader.isAvailable(), isFalse);
    expect(await reader.readWeight(), isNull);
    expect(await reader.readBodyFatPercent(), isNull);
  });
}
