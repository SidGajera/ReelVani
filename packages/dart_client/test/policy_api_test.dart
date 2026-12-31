import 'package:test/test.dart';
import 'package:reelvani_api/reelvani_api.dart';


/// tests for PolicyApi
void main() {
  final instance = ReelvaniApi().getPolicyApi();

  group(PolicyApi, () {
    // Get the latest saved Policy Shield check for a project
    //
    //Future<PolicyCheckResponse> getPolicyCheckV1ProjectsProjectIdPolicyCheckGet(String projectId, { String xBusinessId, String authorization }) async
    test('test getPolicyCheckV1ProjectsProjectIdPolicyCheckGet', () async {
      // TODO
    });

    // Run Policy Shield (music licence, risky claims, blame copy, Face Lock) and save row
    //
    //Future<PolicyCheckResponse> postPolicyCheckV1ProjectsProjectIdPolicyCheckPost(String projectId, PolicyCheckRequestBody policyCheckRequestBody, { String xBusinessId, String authorization }) async
    test('test postPolicyCheckV1ProjectsProjectIdPolicyCheckPost', () async {
      // TODO
    });

  });
}
