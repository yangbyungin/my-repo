import 'dart:convert';

import '../../core/errors/app_exception.dart';
import '../../gemini/gemini_models.dart';
import 'gemini_meal_parser.dart';

class GeminiInbodyParser {
  GeminiInbodyResult parse(String raw) {
    final jsonText = extractJson(raw);
    final decoded = jsonDecode(jsonText);
    if (decoded is! Map) {
      throw AppException('인바디 분석 결과를 읽지 못했습니다. 직접 입력해 주세요.');
    }
    final map = Map<String, dynamic>.from(decoded);
    return GeminiInbodyResult(
      weightKg: parseNullableNumber(map['weight_kg'] ?? map['weight']),
      skeletalMuscleKg: parseNullableNumber(
        map['skeletal_muscle_kg'] ?? map['skeletal_muscle'] ?? map['smm'],
      ),
      bodyFatPercent: parseNullableNumber(
        map['body_fat_percent'] ?? map['body_fat'] ?? map['pbf'],
      ),
      visceralFat: parseNullableNumber(
        map['visceral_fat'] ?? map['visceral_fat_level'] ?? map['vfl'],
      ),
      rawJson: jsonText,
    );
  }
}
