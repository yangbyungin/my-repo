import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../core/constants/gemini_defaults.dart';
import '../core/errors/app_exception.dart';
import '../core/utils/path_utils.dart';
import '../data/repositories/settings_repository.dart';
import '../domain/services/gemini_inbody_parser.dart';
import '../domain/services/gemini_meal_parser.dart';
import 'gemini_models.dart';
import 'gemini_prompts.dart';

class GeminiClient {
  GeminiClient({
    required SettingsRepository settings,
    http.Client? httpClient,
    GeminiMealParser? mealParser,
    GeminiInbodyParser? inbodyParser,
  })  : _settings = settings, // ignore: prefer_initializing_formals
        _http = httpClient ?? http.Client(),
        _mealParser = mealParser ?? GeminiMealParser(),
        _inbodyParser = inbodyParser ?? GeminiInbodyParser();

  final SettingsRepository _settings;
  final http.Client _http;
  final GeminiMealParser _mealParser;
  final GeminiInbodyParser _inbodyParser;

  Future<bool> canCall() async {
    final settings = await _settings.get();
    return settings.hasGeminiKey;
  }

  Future<GeminiMealResult> analyzeMeal(String imagePath) async {
    final raw = await _generate(imagePath, GeminiPrompts.meal);
    return _mealParser.parse(raw);
  }

  Future<GeminiInbodyResult> analyzeInbody(String imagePath) async {
    final raw = await _generate(imagePath, GeminiPrompts.inbody);
    return _inbodyParser.parse(raw);
  }

  Future<String> _generate(String imagePath, String prompt) async {
    final settings = await _settings.get();
    if (!settings.hasGeminiKey) {
      throw AppException('Gemini API 키가 없어 분석을 건너뜁니다. 직접 입력해 주세요.');
    }
    final model = (settings.geminiModel == null ||
            settings.geminiModel!.trim().isEmpty)
        ? GeminiDefaults.flashModel
        : settings.geminiModel!.trim();
    final bytes = await File(imagePath).readAsBytes();
    final uri = Uri.https(
      GeminiDefaults.apiHost,
      '/v1beta/models/$model:generateContent',
    );
    late final http.Response response;
    try {
      response = await _http
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'x-goog-api-key': settings.geminiApiKey!.trim(),
            },
            body: jsonEncode({
              'contents': [
                {
                  'role': 'user',
                  'parts': [
                    {'text': prompt},
                    {
                      'inline_data': {
                        'mime_type': PathUtils.mimeTypeOf(imagePath),
                        'data': base64Encode(bytes),
                      },
                    },
                  ],
                },
              ],
              'generationConfig': {
                'responseMimeType': 'application/json',
              },
            }),
          )
          .timeout(const Duration(seconds: 45));
    } on TimeoutException {
      throw AppException('Gemini 응답이 늦어 분석을 중단했습니다. 직접 입력해 주세요.');
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw AppException(
        'Gemini 호출에 실패했습니다 (${response.statusCode}). 직접 입력해 주세요.',
      );
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! Map) {
      throw AppException('Gemini 응답을 읽지 못했습니다. 직접 입력해 주세요.');
    }
    final candidates = decoded['candidates'];
    if (candidates is! List || candidates.isEmpty) {
      throw AppException('Gemini가 결과를 주지 않았습니다. 직접 입력해 주세요.');
    }
    final content = candidates.first['content'];
    final parts = content is Map ? content['parts'] : null;
    if (parts is! List || parts.isEmpty) {
      throw AppException('Gemini 응답이 비어 있습니다. 직접 입력해 주세요.');
    }
    final text = parts
        .whereType<Map>()
        .map((part) => part['text'])
        .whereType<String>()
        .join('\n')
        .trim();
    if (text.isEmpty) {
      throw AppException('Gemini 응답이 비어 있습니다. 직접 입력해 주세요.');
    }
    return text;
  }
}
