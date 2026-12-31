import 'package:test/test.dart';
import 'package:reelvani_api/reelvani_api.dart';


/// tests for RenderApi
void main() {
  final instance = ReelvaniApi().getRenderApi();

  group(RenderApi, () {
    // Create render job + per-option outputs (Policy Shield + atomic quota checked first)
    //
    //Future<GenerateResponse> postGenerateV1ProjectsProjectIdGeneratePost(String projectId, GenerateRequestBody generateRequestBody, { String xBusinessId, String authorization }) async
    test('test postGenerateV1ProjectsProjectIdGeneratePost', () async {
      // TODO
    });

    // P1-21 partial retry: re-queue only failed render outputs, keeping done ones
    //
    //Future<RetryFailedResponse> postRetryFailedOutputsV1JobsJobIdRetryFailedPost(String jobId, { String xBusinessId, String authorization }) async
    test('test postRetryFailedOutputsV1JobsJobIdRetryFailedPost', () async {
      // TODO
    });

  });
}
