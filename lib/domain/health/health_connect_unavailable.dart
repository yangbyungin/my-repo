import 'health_connect_reader.dart';

/// 현재는 항상 미연동. 권한 요청과 실제 조회는 하지 않는다.
class HealthConnectUnavailable implements HealthConnectReader {
  const HealthConnectUnavailable();

  @override
  Future<bool> isAvailable() async => false;

  @override
  Future<double?> readWeight() async => null;

  @override
  Future<double?> readBodyFatPercent() async => null;
}
