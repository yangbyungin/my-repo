/// Health Connect에서 체중·체지방률을 읽어오는 계약.
/// 실제 SDK 연동은 이후 단계에서 붙인다.
abstract class HealthConnectReader {
  Future<bool> isAvailable();

  Future<double?> readWeight();

  Future<double?> readBodyFatPercent();
}
