import 'package:test/test.dart';
import 'package:reelvani_api/reelvani_api.dart';


/// tests for HealthApi
void main() {
  final instance = ReelvaniApi().getHealthApi();

  group(HealthApi, () {
    // Health
    //
    //Future<HealthResponse> healthApiV1HealthGet() async
    test('test healthApiV1HealthGet', () async {
      // TODO
    });

    // Health Deep
    //
    //Future<ReadinessResponse> healthDeepApiV1HealthDeepGet() async
    test('test healthDeepApiV1HealthDeepGet', () async {
      // TODO
    });

    // Liveness check
    //
    //Future<HealthResponse> healthHealthGet() async
    test('test healthHealthGet', () async {
      // TODO
    });

    // Readiness check (PostgreSQL, Redis, storage)
    //
    //Future<ReadinessResponse> readyReadyGet() async
    test('test readyReadyGet', () async {
      // TODO
    });

  });
}
