import 'package:test/test.dart';
import 'package:reelvani_api/reelvani_api.dart';


/// tests for JobsApi
void main() {
  final instance = ReelvaniApi().getJobsApi();

  group(JobsApi, () {
    // Stream job progress via Server-Sent Events (falls back to GET /jobs/{id})
    //
    //Future<JsonObject> getJobEventsV1JobsJobIdEventsGet(String jobId, { String xBusinessId, String authorization }) async
    test('test getJobEventsV1JobsJobIdEventsGet', () async {
      // TODO
    });

    // Poll job progress, stage, and per-output states (SSE fallback)
    //
    //Future<JobResponse> getJobV1JobsJobIdGet(String jobId, { String xBusinessId, String authorization }) async
    test('test getJobV1JobsJobIdGet', () async {
      // TODO
    });

    // Request cancellation between stages (keeps completed files)
    //
    //Future<JobCancelResponse> postJobCancelV1JobsJobIdCancelPost(String jobId, { String xBusinessId, String authorization }) async
    test('test postJobCancelV1JobsJobIdCancelPost', () async {
      // TODO
    });

    // Queue a worker-built ZIP containing all completed outputs for a job
    //
    //Future<DownloadAllResponse> postJobDownloadAllV1JobsJobIdDownloadAllPost(String jobId, { String xBusinessId, String authorization }) async
    test('test postJobDownloadAllV1JobsJobIdDownloadAllPost', () async {
      // TODO
    });

    // Create an idempotent background job (double tap returns existing job)
    //
    //Future<JobResponse> postJobV1JobsPost(JobCreateBody jobCreateBody, { String xBusinessId, String authorization }) async
    test('test postJobV1JobsPost', () async {
      // TODO
    });

  });
}
