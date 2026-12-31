import 'package:test/test.dart';
import 'package:reelvani_api/reelvani_api.dart';


/// tests for ShareApi
void main() {
  final instance = ReelvaniApi().getShareApi();

  group(ShareApi, () {
    // Resolve a 7-day share link into a fresh <=15-min signed storage URL
    //
    //Future<JsonObject> getShareRedirectShareTokenGet(String token) async
    test('test getShareRedirectShareTokenGet', () async {
      // TODO
    });

  });
}
