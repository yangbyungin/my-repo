import 'dart:convert';

import '../../core/errors/app_exception.dart';
import '../../gemini/gemini_models.dart';

class GeminiMealParser {
  GeminiMealResult parse(String raw) {
    final jsonText = extractJson(raw);
    final decoded = jsonDecode(jsonText);
    final items = <GeminiMealItem>[];
    if (decoded is Map<String, dynamic> && decoded['items'] is List) {
      for (final entry in decoded['items'] as List) {
        if (entry is Map) {
          items.add(_item(Map<String, dynamic>.from(entry)));
        }
      }
    } else if (decoded is Map<String, dynamic>) {
      items.add(_item(decoded));
    } else if (decoded is List) {
      for (final entry in decoded) {
        if (entry is Map) {
          items.add(_item(Map<String, dynamic>.from(entry)));
        }
      }
    }
    if (items.isEmpty) {
      throw AppException('식단 분석 결과에서 메뉴를 찾지 못했습니다. 직접 입력해 주세요.');
    }
    return GeminiMealResult(items: items, rawJson: jsonText);
  }

  GeminiMealItem _item(Map<String, dynamic> map) {
    final name = (map['menu_name'] ?? map['menuName'] ?? map['name'] ?? '')
        .toString()
        .trim();
    return GeminiMealItem(
      menuName: name.isEmpty ? '메뉴' : name,
      kcal: _num(map['kcal'] ?? map['calories']),
      netCarbG: _num(map['net_carb_g'] ?? map['netCarbG'] ?? map['net_carbs']),
      proteinG: _num(map['protein_g'] ?? map['protein']),
      fatG: _num(map['fat_g'] ?? map['fat']),
      sugarG: _num(map['sugar_g'] ?? map['sugar']),
      sodiumMg: _num(map['sodium_mg'] ?? map['sodium']),
    );
  }
}

double? parseNullableNumber(Object? value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  final text = value.toString().trim();
  if (text.isEmpty || text.toLowerCase() == 'null') return null;
  return double.tryParse(text.replaceAll(',', ''));
}

double? _num(Object? value) => parseNullableNumber(value);

String extractJson(String raw) {
  var text = raw.trim();
  if (text.startsWith('```')) {
    text = text.replaceFirst(RegExp(r'^```(?:json)?'), '');
    text = text.replaceFirst(RegExp(r'```$'), '');
    text = text.trim();
  }
  final startObj = text.indexOf('{');
  final startArr = text.indexOf('[');
  var start = -1;
  if (startObj >= 0 && startArr >= 0) {
    start = startObj < startArr ? startObj : startArr;
  } else {
    start = startObj >= 0 ? startObj : startArr;
  }
  if (start < 0) {
    throw AppException('분석 결과를 JSON으로 읽지 못했습니다. 직접 입력해 주세요.');
  }
  final endObj = text.lastIndexOf('}');
  final endArr = text.lastIndexOf(']');
  final end = endObj > endArr ? endObj : endArr;
  if (end <= start) {
    throw AppException('분석 결과를 JSON으로 읽지 못했습니다. 직접 입력해 주세요.');
  }
  return text.substring(start, end + 1);
}
