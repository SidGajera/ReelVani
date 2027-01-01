import 'package:dio/dio.dart';
import 'package:reelvani_api/reelvani_api.dart';

/// Repository strictly wrapping generated RenderApi, JobsApi, BillingApi, and AssetsApi.
class RenderRepository {
  RenderRepository({required Dio dio})
      : _renderApi = RenderApi(dio, standardSerializers),
        _jobsApi = JobsApi(dio, standardSerializers),
        _billingApi = BillingApi(dio, standardSerializers),
        _assetsApi = AssetsApi(dio, standardSerializers);

  final RenderApi _renderApi;
  final JobsApi _jobsApi;
  final BillingApi _billingApi;
  final AssetsApi _assetsApi;

  Future<UsageResponse> getUsage({String? businessId}) async {
    final res = await _billingApi.getUsageV1UsageGet(xBusinessId: businessId);
    final data = res.data;
    if (data == null) throw StateError('Empty usage response');
    return data;
  }

  Future<GenerateResponse> generate({
    required String projectId,
    required String idempotencyKey,
    required GenerateOptions options,
    String? businessId,
  }) async {
    final body = GenerateRequestBody(
      (b) => b
        ..idempotencyKey = idempotencyKey
        ..options.replace(options),
    );
    final res = await _renderApi.postGenerateV1ProjectsProjectIdGeneratePost(
      projectId: projectId,
      generateRequestBody: body,
      xBusinessId: businessId,
      headers: <String, dynamic>{'Idempotency-Key': idempotencyKey},
    );
    final data = res.data;
    if (data == null) throw StateError('Empty generate response');
    return data;
  }

  Future<JobResponse> getJob({required String jobId, String? businessId}) async {
    final res = await _jobsApi.getJobV1JobsJobIdGet(
      jobId: jobId,
      xBusinessId: businessId,
    );
    final data = res.data;
    if (data == null) throw StateError('Empty job response');
    return data;
  }

  Future<void> cancelJob({required String jobId, String? businessId}) async {
    await _jobsApi.postJobCancelV1JobsJobIdCancelPost(
      jobId: jobId,
      xBusinessId: businessId,
    );
  }

  Future<RetryFailedResponse> retryFailedOutputs({
    required String jobId,
    String? businessId,
  }) async {
    final res = await _renderApi.postRetryFailedOutputsV1JobsJobIdRetryFailedPost(
      jobId: jobId,
      xBusinessId: businessId,
    );
    final data = res.data;
    if (data == null) throw StateError('Empty retry response');
    return data;
  }

  Future<DownloadAllResponse> requestDownloadAllZip({
    required String jobId,
    String? businessId,
  }) async {
    final res = await _jobsApi.postJobDownloadAllV1JobsJobIdDownloadAllPost(
      jobId: jobId,
      xBusinessId: businessId,
    );
    final data = res.data;
    if (data == null) throw StateError('Empty download-all response');
    return data;
  }

  Future<SignedAssetUrlResponse> getDownloadUrl({
    required String assetId,
    String? businessId,
  }) async {
    final res = await _assetsApi.getAssetUrlV1AssetsAssetIdUrlGet(
      assetId: assetId,
      download: true,
      xBusinessId: businessId,
    );
    final data = res.data;
    if (data == null) throw StateError('Empty signed asset URL response');
    return data;
  }

  Future<ShareLinkResponse> createShareLink({
    required String assetId,
    String? businessId,
  }) async {
    final res = await _assetsApi.postAssetShareLinkV1AssetsAssetIdShareLinkPost(
      assetId: assetId,
      xBusinessId: businessId,
    );
    final data = res.data;
    if (data == null) throw StateError('Empty share link response');
    return data;
  }
}
