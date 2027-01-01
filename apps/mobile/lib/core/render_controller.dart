import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reelvani_api/reelvani_api.dart';
import 'package:uuid/uuid.dart';
import 'auth_controller.dart';
import 'error_mapper.dart';
import 'push_registration.dart';
import 'render_repository.dart';
import 'render_services.dart';
import 'token_store.dart';

/// Explicit state machine helper for render progress terminal states.
bool isTerminalJobState(JobResponseStateEnum? state) {
  return state == JobResponseStateEnum.done ||
      state == JobResponseStateEnum.partial ||
      state == JobResponseStateEnum.failed ||
      state == JobResponseStateEnum.cancelled;
}

/// Polling backoff schedule: starts at 3 s, backs off up to 10 s cap.
Duration nextPollDelay(int attempt) {
  const stepsSeconds = [3, 5, 8, 10];
  final idx = attempt.clamp(0, stepsSeconds.length - 1);
  return Duration(seconds: stepsSeconds[idx]);
}

class RenderFlowState {
  RenderFlowState({
    this.isLoadingUsage = false,
    this.usage,
    GenerateOptions? options,
    this.isGenerating = false,
    this.activeJob,
    this.lastJobId,
    this.isOffline = false,
    this.isInBackground = false,
    this.pollAttempt = 0,
    this.notificationAsked = false,
    this.notificationGranted = false,
    this.zipQueued = false,
    this.lastShareUrl,
    this.errorMessage,
  }) : options = options ?? GenerateOptions();

  final bool isLoadingUsage;
  final UsageResponse? usage;
  final GenerateOptions options;
  final bool isGenerating;
  final JobResponse? activeJob;
  final String? lastJobId;
  final bool isOffline;
  final bool isInBackground;
  final int pollAttempt;
  final bool notificationAsked;
  final bool notificationGranted;
  final bool zipQueued;
  final String? lastShareUrl;
  final String? errorMessage;

  bool get isStudioPlan => (usage?.planCode ?? 'free').toLowerCase() == 'studio';

  /// Returns null for unlimited plans, or >= 0 remaining renders for capped plans.
  int? get quotaLeft {
    final limit = usage?.limit;
    if (limit == null) return null;
    final left = limit - (usage?.used ?? 0);
    return left < 0 ? 0 : left;
  }

  bool get canGenerate {
    if (isGenerating) return false;
    final left = quotaLeft;
    if (left != null && left <= 0) return false;
    return true;
  }

  RenderFlowState copyWith({
    bool? isLoadingUsage,
    UsageResponse? usage,
    GenerateOptions? options,
    bool? isGenerating,
    JobResponse? activeJob,
    String? lastJobId,
    bool? isOffline,
    bool? isInBackground,
    int? pollAttempt,
    bool? notificationAsked,
    bool? notificationGranted,
    bool? zipQueued,
    String? lastShareUrl,
    String? errorMessage,
    bool clearError = false,
  }) {
    return RenderFlowState(
      isLoadingUsage: isLoadingUsage ?? this.isLoadingUsage,
      usage: usage ?? this.usage,
      options: options ?? this.options,
      isGenerating: isGenerating ?? this.isGenerating,
      activeJob: activeJob ?? this.activeJob,
      lastJobId: lastJobId ?? this.lastJobId,
      isOffline: isOffline ?? this.isOffline,
      isInBackground: isInBackground ?? this.isInBackground,
      pollAttempt: pollAttempt ?? this.pollAttempt,
      notificationAsked: notificationAsked ?? this.notificationAsked,
      notificationGranted: notificationGranted ?? this.notificationGranted,
      zipQueued: zipQueued ?? this.zipQueued,
      lastShareUrl: lastShareUrl ?? this.lastShareUrl,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

final Provider<RenderRepository> renderRepositoryProvider = Provider<RenderRepository>(
  (ref) => RenderRepository(dio: ref.watch(apiClientProvider).dio),
);

final Provider<NotificationPermissionService> notificationPermissionServiceProvider =
    Provider<NotificationPermissionService>(
  (ref) => const UnconfiguredNotificationPermissionService(),
);

final Provider<PushRegistrationService> pushRegistrationServiceProvider =
    Provider<PushRegistrationService>(
  (ref) => PushRegistrationService(MobileApi(ref.watch(apiClientProvider).dio, standardSerializers)),
);

final Provider<GallerySaverService> gallerySaverServiceProvider =
    Provider<GallerySaverService>((ref) => const UnconfiguredGallerySaverService());

final Provider<SystemShareService> systemShareServiceProvider =
    Provider<SystemShareService>((ref) => const UnconfiguredSystemShareService());

final StateNotifierProvider<RenderController, RenderFlowState> renderControllerProvider =
    StateNotifierProvider<RenderController, RenderFlowState>((ref) {
  return RenderController(
    repo: ref.watch(renderRepositoryProvider),
    tokenStore: ref.watch(tokenStoreProvider),
    notifService: ref.watch(notificationPermissionServiceProvider),
    pushService: ref.watch(pushRegistrationServiceProvider),
    gallerySaver: ref.watch(gallerySaverServiceProvider),
    shareService: ref.watch(systemShareServiceProvider),
  );
});

class RenderController extends StateNotifier<RenderFlowState> {
  RenderController({
    required RenderRepository repo,
    required TokenStore tokenStore,
    required NotificationPermissionService notifService,
    required PushRegistrationService pushService,
    required GallerySaverService gallerySaver,
    required SystemShareService shareService,
  })  : _repo = repo,
        _tokenStore = tokenStore,
        _notifService = notifService,
        _pushService = pushService,
        _gallerySaver = gallerySaver,
        _shareService = shareService,
        super(RenderFlowState());

  final RenderRepository _repo;
  final TokenStore _tokenStore;
  final NotificationPermissionService _notifService;
  final PushRegistrationService _pushService;
  final GallerySaverService _gallerySaver;
  final SystemShareService _shareService;

  Timer? _pollTimer;
  String? _inFlightKey;
  bool _inFlightLock = false;
  String? _pollingJobId;

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  /// Loads plan usage & sets plan-aware defaults (Free: 9:16 only; Studio: 9:16 + cover + SRT + 1:1).
  Future<void> loadUsageAndDefaults() async {
    state = state.copyWith(isLoadingUsage: true, clearError: true);
    try {
      final bizId = await _tokenStore.readActiveBusinessId();
      final usage = await _repo.getUsage(businessId: bizId);
      final isStudio = usage.planCode.toLowerCase() == 'studio';
      final defaults = GenerateOptions(
        (b) => b
          ..reel916 = GenerateOptionsReel916Enum.true_
          ..coverWithLogo = isStudio
          ..srt = isStudio
          ..square11 = isStudio
          ..mp3 = false
          ..hindiVersion = false
          ..englishVersion = false
          ..hookVariants = false,
      );
      state = state.copyWith(
        isLoadingUsage: false,
        usage: usage,
        options: defaults,
      );
    } catch (e) {
      final mapped = mapDioError(e);
      state = state.copyWith(
        isLoadingUsage: false,
        isOffline: mapped.kind == AppErrorKind.offline,
        errorMessage: mapped.message ?? mapped.code,
      );
    }
  }

  void updateOptions(GenerateOptions next) {
    state = state.copyWith(
      options: next.rebuild((b) => b..reel916 = GenerateOptionsReel916Enum.true_),
    );
  }

  /// Asks for notification permission with plain reason, then registers the FCM token.
  Future<bool> requestNotificationsAndRegisterPush() async {
    final res = await _notifService.requestPermissionAndGetToken();
    state = state.copyWith(
      notificationAsked: true,
      notificationGranted: res.granted,
    );
    if (res.granted && res.fcmToken != null && res.fcmToken!.isNotEmpty) {
      try {
        await _pushService.registerTokenForSession(fcmToken: res.fcmToken!);
      } catch (_) {}
    }
    return res.granted;
  }

  /// Double-tap-safe generate call: reuses one Idempotency-Key and locks while in flight.
  Future<String?> generate({required String projectId, String? explicitIdempotencyKey}) async {
    if (!state.canGenerate || _inFlightLock) return state.lastJobId;
    _inFlightLock = true;
    _inFlightKey ??= explicitIdempotencyKey ?? const Uuid().v4();
    final key = _inFlightKey!;

    state = state.copyWith(isGenerating: true, clearError: true);
    try {
      final bizId = await _tokenStore.readActiveBusinessId();
      final res = await _repo.generate(
        projectId: projectId,
        idempotencyKey: key,
        options: state.options,
        businessId: bizId,
      );
      state = state.copyWith(
        isGenerating: false,
        lastJobId: res.jobId,
        pollAttempt: 0,
        isOffline: false,
      );
      await pollJobOnce(res.jobId);
      return res.jobId;
    } catch (e) {
      final mapped = mapDioError(e);
      state = state.copyWith(
        isGenerating: false,
        isOffline: mapped.kind == AppErrorKind.offline,
        errorMessage: mapped.message ?? mapped.code,
      );
      return null;
    } finally {
      _inFlightLock = false;
      _inFlightKey = null;
    }
  }

  /// Stops polling when app moves to background; resumes immediately in foreground.
  void setAppInBackground(bool inBackground) {
    state = state.copyWith(isInBackground: inBackground);
    if (inBackground) {
      _pollTimer?.cancel();
      _pollTimer = null;
    } else if (_pollingJobId != null && !isTerminalJobState(state.activeJob?.state)) {
      startPolling(_pollingJobId!);
    }
  }

  void startPolling(String jobId) {
    _pollingJobId = jobId;
    _pollTimer?.cancel();
    if (state.isInBackground) return;
    unawaited(pollJobOnce(jobId));
  }

  void stopPolling() {
    _pollTimer?.cancel();
    _pollTimer = null;
    _pollingJobId = null;
  }

  Future<void> pollJobOnce(String jobId) async {
    _pollingJobId = jobId;
    try {
      final bizId = await _tokenStore.readActiveBusinessId();
      final job = await _repo.getJob(jobId: jobId, businessId: bizId);
      state = state.copyWith(
        activeJob: job,
        lastJobId: job.id,
        isOffline: false,
        clearError: true,
        pollAttempt: isTerminalJobState(job.state) ? 0 : state.pollAttempt + 1,
      );
      if (isTerminalJobState(job.state)) {
        _pollTimer?.cancel();
        _pollTimer = null;
        return;
      }
      if (!state.isInBackground) {
        final delay = nextPollDelay(state.pollAttempt - 1);
        _pollTimer?.cancel();
        _pollTimer = Timer(delay, () => unawaited(pollJobOnce(jobId)));
      }
    } catch (e) {
      final mapped = mapDioError(e);
      // Keep last known activeJob state on offline drops and retry with backoff.
      final nextAttempt = state.pollAttempt + 1;
      state = state.copyWith(
        isOffline: mapped.kind == AppErrorKind.offline,
        pollAttempt: nextAttempt,
        errorMessage: mapped.message ?? mapped.code,
      );
      if (!state.isInBackground) {
        final delay = nextPollDelay(nextAttempt - 1);
        _pollTimer?.cancel();
        _pollTimer = Timer(delay, () => unawaited(pollJobOnce(jobId)));
      }
    }
  }

  Future<void> cancelJob(String jobId) async {
    try {
      final bizId = await _tokenStore.readActiveBusinessId();
      await _repo.cancelJob(jobId: jobId, businessId: bizId);
      stopPolling();
      await pollJobOnce(jobId);
    } catch (e) {
      final mapped = mapDioError(e);
      state = state.copyWith(errorMessage: mapped.message ?? mapped.code);
    }
  }

  /// P1-21 partial/failure retry: re-queues only failed outputs, keeping done ones.
  Future<void> retryFailed(String jobId) async {
    try {
      final bizId = await _tokenStore.readActiveBusinessId();
      await _repo.retryFailedOutputs(jobId: jobId, businessId: bizId);
      state = state.copyWith(pollAttempt: 0, clearError: true);
      startPolling(jobId);
    } catch (e) {
      final mapped = mapDioError(e);
      state = state.copyWith(errorMessage: mapped.message ?? mapped.code);
    }
  }

  Future<bool> downloadOutputToGallery({
    required String assetId,
    required String filename,
    String mimeType = 'video/mp4',
  }) async {
    try {
      final bizId = await _tokenStore.readActiveBusinessId();
      final signed = await _repo.getDownloadUrl(assetId: assetId, businessId: bizId);
      return await _gallerySaver.downloadAndSaveToGallery(
        signedUrl: signed.url,
        filename: filename,
        mimeType: mimeType,
      );
    } catch (_) {
      return false;
    }
  }

  Future<bool> requestZipDownload(String jobId) async {
    try {
      final bizId = await _tokenStore.readActiveBusinessId();
      await _repo.requestDownloadAllZip(jobId: jobId, businessId: bizId);
      state = state.copyWith(zipQueued: true);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Generates a 7-day signed short link from the API and copies it to clipboard.
  Future<String?> createAndCopyShareLink(String assetId) async {
    try {
      final bizId = await _tokenStore.readActiveBusinessId();
      final res = await _repo.createShareLink(assetId: assetId, businessId: bizId);
      await _shareService.copyText(res.shareUrl);
      state = state.copyWith(lastShareUrl: res.shareUrl);
      return res.shareUrl;
    } catch (_) {
      return null;
    }
  }

  Future<void> shareToPlatform({
    required String platform,
    required String assetId,
    required String title,
  }) async {
    final link = state.lastShareUrl ?? await createAndCopyShareLink(assetId);
    await _shareService.shareToPlatform(
      platform: platform,
      title: title,
      shareUrl: link,
    );
  }
}
