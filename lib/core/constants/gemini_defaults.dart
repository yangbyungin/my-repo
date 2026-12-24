/// 설정에 모델명이 비어 있을 때만 쓰는 호출용 기본값.
/// 계획서에는 Flash 모델만 적혀 있어 DB에는 시드하지 않는다.
class GeminiDefaults {
  static const String flashModel = 'gemini-3.8-flash';
  static const String apiHost = 'generativelanguage.googleapis.com';
}
