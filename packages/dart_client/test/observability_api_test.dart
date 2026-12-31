import 'package:test/test.dart';
import 'package:reelvani_api/reelvani_api.dart';


/// tests for ObservabilityApi
void main() {
  final instance = ReelvaniApi().getObservabilityApi();

  group(ObservabilityApi, () {
    // Queue depth signal for host/systemd worker autoscaling
    //
    //Future<BuiltMap<String, JsonObject?>> autoscaleSignalMetricsAutoscaleGet() async
    test('test autoscaleSignalMetricsAutoscaleGet', () async {
      // TODO
    });

  });
}
