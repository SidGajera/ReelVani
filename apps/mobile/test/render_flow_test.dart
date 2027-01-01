import 'package:built_collection/built_collection.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reelvani_api/reelvani_api.dart';
import 'package:reelvani_mobile/core/push_registration.dart';
import 'package:reelvani_mobile/core/render_controller.dart';
import 'package:reelvani_mobile/core/render_repository.dart';
import 'package:reelvani_mobile/core/render_services.dart';
import 'package:reelvani_mobile/core/token_store.dart';

class _MemStore implements SecureKeyValueStore {
  final Map<String, String> data = {};
  @override
  Future<void> delete(String key) async => data.remove(key);
  @override
  Future<String?> read(String key) async => data[key];
  @override
  Future<void> write(String key, String value) async => data[key] = value;
}

class _FakeNotif implements NotificationPermissionService {
  @override
  Future<({bool granted, String? fcmToken})> requestPermissionAndGetToken() async =>
      (granted: true, fcmToken: 'fcm-token-123');
}

class _FakePush extends PushRegistrationService {
  _FakePush() : super(MobileApi(Dio(), standardSerializers));
  String? registeredToken;

  @override
  Future<void> registerTokenForSession({
    required String fcmToken,
    PushTokenBodyPlatformEnum platform = PushTokenBodyPlatformEnum.android,
  }) async {
    registeredToken = fcmToken;
  }
}

class _FakeGallery implements GallerySaverService {
  @override
  Future<bool> downloadAndSaveToGallery({
    required String signedUrl,
    required String filename,
    required String mimeType,
  }) async =>
      true;
}

class _FakeShare implements SystemShareService {
  String? copied;
  String? sharedPlatform;

  @override
  Future<void> copyText(String text) async => copied = text;

  @override
  Future<void> shareToPlatform({
    required String platform,
    required String title,
    String? filePath,
    String? shareUrl,
  }) async {
    sharedPlatform = platform;
  }
}

class _FakeRenderRepo extends RenderRepository {
  _FakeRenderRepo() : super(dio: Dio());

  int generateCalls = 0;
  String? lastIdempotencyKey;
  int retryCalls = 0;
  int cancelCalls = 0;
  bool throwOffline = false;
  UsageResponse usage = UsageResponse(
    (b) => b
      ..businessId = 'b1'
      ..planCode = 'free'
      ..used = 1
      ..limit = 3
      ..billingEnabled = true
      ..maxMinutesPerVideo = 3
      ..watermarkFree = false
      ..resetsOn = DateTime.utc(2027, 2, 1),
  );
  JobResponse job = JobResponse(
    (b) => b
      ..id = 'job-1'
      ..businessId = 'b1'
      ..projectId = 'proj-1'
      ..attempt = 1
      ..progressPct = 50
      ..state = JobResponseStateEnum.running
      ..outputs = ListBuilder<JobOutputItem>([
        JobOutputItem(
          (o) => o
            ..id = 'out-1'
            ..kind = 'reel_9_16'
            ..state = JobOutputItemStateEnum.done
            ..progressPct = 100
            ..assetId = 'asset-out-1',
        ),
        JobOutputItem(
          (o) => o
            ..id = 'out-2'
            ..kind = 'square_1_1'
            ..state = JobOutputItemStateEnum.failed
            ..progressPct = 40,
        ),
      ]),
  );

  @override
  Future<UsageResponse> getUsage({String? businessId}) async => usage;

  @override
  Future<GenerateResponse> generate({
    required String projectId,
    required String idempotencyKey,
    required GenerateOptions options,
    String? businessId,
  }) async {
    generateCalls++;
    lastIdempotencyKey = idempotencyKey;
    await Future<void>.delayed(const Duration(milliseconds: 25));
    return GenerateResponse(
      (b) => b
        ..jobId = 'job-1'
        ..businessId = businessId ?? 'b1'
        ..projectId = projectId
        ..planCode = usage.planCode
        ..progressPct = 0
        ..state = GenerateResponseStateEnum.queued
        ..watermarkFree = usage.watermarkFree
        ..createdAt = DateTime.utc(2027, 1, 1)
        ..outputs = ListBuilder<RenderOutputResponse>(),
    );
  }

  @override
  Future<JobResponse> getJob({required String jobId, String? businessId}) async {
    if (throwOffline) {
      throw DioException(
        requestOptions: RequestOptions(path: '/v1/jobs/$jobId'),
        type: DioExceptionType.connectionError,
      );
    }
    return job;
  }

  @override
  Future<void> cancelJob({required String jobId, String? businessId}) async {
    cancelCalls++;
    job = job.rebuild((b) => b..state = JobResponseStateEnum.cancelled);
  }

  @override
  Future<RetryFailedResponse> retryFailedOutputs({
    required String jobId,
    String? businessId,
  }) async {
    retryCalls++;
    job = job.rebuild((b) => b
      ..state = JobResponseStateEnum.done
      ..progressPct = 100);
    return RetryFailedResponse(
      (b) => b
        ..jobId = jobId
        ..keptDoneCount = 1
        ..retriedOutputIds = ListBuilder<String>(['out-2'])
        ..state = RetryFailedResponseStateEnum.queued,
    );
  }

  @override
  Future<ShareLinkResponse> createShareLink({
    required String assetId,
    String? businessId,
  }) async =>
      ShareLinkResponse(
        (b) => b
          ..assetId = assetId
          ..shareUrl = 'https://reelvani.app/share/abc7days'
          ..expiresInSeconds = 604800,
      );
}

void main() {
  test('Polling backoff increases from 3s and caps at 10s', () {
    expect(nextPollDelay(0), const Duration(seconds: 3));
    expect(nextPollDelay(1), const Duration(seconds: 5));
    expect(nextPollDelay(2), const Duration(seconds: 8));
    expect(nextPollDelay(3), const Duration(seconds: 10));
    expect(nextPollDelay(10), const Duration(seconds: 10));
  });

  test('Double-tap generate sends EXACTLY 1 request with one Idempotency-Key', () async {
    final mem = _MemStore();
    final repo = _FakeRenderRepo();
    final ctrl = RenderController(
      repo: repo,
      tokenStore: TokenStore(mem),
      notifService: _FakeNotif(),
      pushService: _FakePush(),
      gallerySaver: _FakeGallery(),
      shareService: _FakeShare(),
    );
    await ctrl.loadUsageAndDefaults();

    await Future.wait([
      ctrl.generate(projectId: 'proj-1', explicitIdempotencyKey: 'idem-same'),
      ctrl.generate(projectId: 'proj-1', explicitIdempotencyKey: 'idem-same'),
    ]);

    expect(repo.generateCalls, 1);
    expect(repo.lastIdempotencyKey, 'idem-same');
    ctrl.stopPolling();
    ctrl.dispose();
  });

  test('Quota 0 disables generate and Studio plan sets Studio defaults', () async {
    final mem = _MemStore();
    final repo = _FakeRenderRepo()
      ..usage = UsageResponse(
        (b) => b
          ..businessId = 'b1'
          ..planCode = 'free'
          ..used = 3
          ..limit = 3
          ..billingEnabled = true
          ..maxMinutesPerVideo = 3
          ..watermarkFree = false
          ..resetsOn = DateTime.utc(2027, 2, 1),
      );
    final ctrl = RenderController(
      repo: repo,
      tokenStore: TokenStore(mem),
      notifService: _FakeNotif(),
      pushService: _FakePush(),
      gallerySaver: _FakeGallery(),
      shareService: _FakeShare(),
    );
    await ctrl.loadUsageAndDefaults();
    expect(ctrl.state.quotaLeft, 0);
    expect(ctrl.state.canGenerate, isFalse);

    repo.usage = repo.usage.rebuild((b) => b
      ..planCode = 'studio'
      ..limit = null
      ..watermarkFree = true);
    await ctrl.loadUsageAndDefaults();
    expect(ctrl.state.quotaLeft, isNull);
    expect(ctrl.state.canGenerate, isTrue);
    expect(ctrl.state.options.coverWithLogo, isTrue);
    expect(ctrl.state.options.srt, isTrue);
    ctrl.dispose();
  });

  test('Partial success retries failed outputs to done and offline keeps last known state',
      () async {
    final mem = _MemStore();
    final repo = _FakeRenderRepo();
    final push = _FakePush();
    final share = _FakeShare();
    final ctrl = RenderController(
      repo: repo,
      tokenStore: TokenStore(mem),
      notifService: _FakeNotif(),
      pushService: push,
      gallerySaver: _FakeGallery(),
      shareService: share,
    );

    final notifOk = await ctrl.requestNotificationsAndRegisterPush();
    expect(notifOk, isTrue);
    expect(push.registeredToken, 'fcm-token-123');

    repo.job = repo.job.rebuild((b) => b
      ..state = JobResponseStateEnum.partial
      ..progressPct = 70);
    await ctrl.pollJobOnce('job-1');
    expect(ctrl.state.activeJob?.state, JobResponseStateEnum.partial);

    // Drop network -> last known state stays visible.
    repo.throwOffline = true;
    await ctrl.pollJobOnce('job-1');
    expect(ctrl.state.isOffline, isTrue);
    expect(ctrl.state.activeJob?.progressPct, 70);

    // Network back + retry failed outputs -> done.
    repo.throwOffline = false;
    await ctrl.retryFailed('job-1');
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(repo.retryCalls, 1);
    expect(ctrl.state.activeJob?.state, JobResponseStateEnum.done);

    // 7-day share link copies exact URL.
    final link = await ctrl.createAndCopyShareLink('asset-out-1');
    expect(link, 'https://reelvani.app/share/abc7days');
    expect(share.copied, 'https://reelvani.app/share/abc7days');

    // Push route resolution opens right project/job.
    expect(
      routeForPushPayload({'job_id': 'j9', 'project_id': 'p2', 'state': 'done'}),
      '/ready/j9?projectId=p2',
    );
    expect(
      routeForPushPayload({'job_id': 'j9', 'project_id': 'p2', 'state': 'running'}),
      '/progress/j9?projectId=p2',
    );

    ctrl.setAppInBackground(true);
    expect(ctrl.state.isInBackground, isTrue);
    ctrl.stopPolling();
    ctrl.dispose();
  });
}
