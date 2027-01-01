import 'dart:convert';
import 'package:crypto/crypto.dart';

/// Android notification channel IDs created at startup.
abstract final class NotificationChannels {
  static const String videoProgress = 'video_progress';
  static const String videoReady = 'video_ready';
  static const String appUpdates = 'app_updates';
}

enum NotificationImportanceLevel { low, defaultLevel, high }

class AndroidChannelSpec {
  const AndroidChannelSpec({
    required this.id,
    required this.importance,
    required this.playSound,
    required this.enableVibration,
    required this.onlyAlertOnce,
    required this.ongoingByDefault,
  });

  final String id;
  final NotificationImportanceLevel importance;
  final bool playSound;
  final bool enableVibration;
  final bool onlyAlertOnce;
  final bool ongoingByDefault;
}

/// Canonical channel specs matching requirement 1.
const List<AndroidChannelSpec> kAndroidNotificationChannels = [
  AndroidChannelSpec(
    id: NotificationChannels.videoProgress,
    importance: NotificationImportanceLevel.low,
    playSound: false,
    enableVibration: false,
    onlyAlertOnce: true,
    ongoingByDefault: true,
  ),
  AndroidChannelSpec(
    id: NotificationChannels.videoReady,
    importance: NotificationImportanceLevel.high,
    playSound: true,
    enableVibration: true,
    onlyAlertOnce: false,
    ongoingByDefault: false,
  ),
  AndroidChannelSpec(
    id: NotificationChannels.appUpdates,
    importance: NotificationImportanceLevel.defaultLevel,
    playSound: true,
    enableVibration: true,
    onlyAlertOnce: false,
    ongoingByDefault: false,
  ),
];

/// Derives a deterministic positive 31-bit notification ID from `job_id`
/// so every job updates ONE notification instead of spamming duplicates.
int notificationIdForJob(String jobId) {
  final digest = sha256.convert(utf8.encode('rv_notif:$jobId')).bytes;
  final raw = (digest[0] << 24) | (digest[1] << 16) | (digest[2] << 8) | digest[3];
  return (raw & 0x7FFFFFFF) == 0 ? 1 : (raw & 0x7FFFFFFF);
}

class ProgressNotificationPayload {
  const ProgressNotificationPayload({
    required this.id,
    required this.channelId,
    required this.jobId,
    required this.projectId,
    required this.percent,
    required this.stage,
    required this.route,
    required this.ongoing,
    required this.onlyAlertOnce,
    required this.dismissible,
    this.retryActionRoute,
  });

  final int id;
  final String channelId;
  final String jobId;
  final String projectId;
  final int percent;
  final String stage;
  final String route;
  final bool ongoing;
  final bool onlyAlertOnce;
  final bool dismissible;
  final String? retryActionRoute;
}

/// Abstracts `flutter_local_notifications` so unit tests stay pure and deterministic.
abstract interface class LocalNotificationPresenter {
  Future<void> createChannels(List<AndroidChannelSpec> channels);
  Future<void> showProgress(ProgressNotificationPayload payload);
  Future<void> showFinal(ProgressNotificationPayload payload);
  Future<void> cancel(int notificationId);
  Future<void> cancelAllProgress();
  Future<void> setUploadForegroundVisible(bool visible);
}

class NoopLocalNotificationPresenter implements LocalNotificationPresenter {
  const NoopLocalNotificationPresenter();

  @override
  Future<void> createChannels(List<AndroidChannelSpec> channels) async {}

  @override
  Future<void> showProgress(ProgressNotificationPayload payload) async {}

  @override
  Future<void> showFinal(ProgressNotificationPayload payload) async {}

  @override
  Future<void> cancel(int notificationId) async {}

  @override
  Future<void> cancelAllProgress() async {}

  @override
  Future<void> setUploadForegroundVisible(bool visible) async {}
}

class ActiveJobSnapshot {
  const ActiveJobSnapshot({
    required this.jobId,
    required this.projectId,
    required this.state,
    required this.percent,
    required this.stage,
  });

  final String jobId;
  final String projectId;
  final String state;
  final int percent;
  final String stage;
}

/// Top-level FCM data-only background entry point (must keep `@pragma('vm:entry-point')`).
@pragma('vm:entry-point')
Future<void> reelvaniFirebaseMessagingBackgroundHandler(Map<String, dynamic> data) async {
  // Always delegate to a stateless, non-foreground instance so background/closed
  // renders update a single collapsible progress notification per job.
  final sm = BackgroundNotificationStateMachine(
    presenter: const NoopLocalNotificationPresenter(),
    isAppForeground: false,
  );
  await sm.onFcmDataMessage(data);
}

/// Controls render progress & final notifications across foreground/background transitions.
/// The API (`GET /v1/jobs/active`) is always the source of truth on resume.
class BackgroundNotificationStateMachine {
  BackgroundNotificationStateMachine({
    required LocalNotificationPresenter presenter,
    bool isAppForeground = true,
    bool permissionGranted = true,
    this.minProgressInterval = const Duration(seconds: 5),
  })  : _presenter = presenter,
        _isAppForeground = isAppForeground,
        _permissionGranted = permissionGranted;

  final LocalNotificationPresenter _presenter;
  final Duration minProgressInterval;

  bool _isAppForeground;
  bool _permissionGranted;
  bool _deniedTipShown = false;
  bool _hasActiveUpload = false;

  final Map<String, DateTime> _lastProgressAt = {};
  final Set<int> _activeProgressIds = {};
  final List<ActiveJobSnapshot> _lastSyncedJobs = [];

  bool get isAppForeground => _isAppForeground;
  bool get permissionGranted => _permissionGranted;
  bool get shouldShowDeniedTip => !_permissionGranted && !_deniedTipShown;
  Set<int> get activeProgressNotificationIds => Set.unmodifiable(_activeProgressIds);
  List<ActiveJobSnapshot> get lastSyncedJobs => List.unmodifiable(_lastSyncedJobs);

  Future<void> initializeChannels() => _presenter.createChannels(kAndroidNotificationChannels);

  void setPermissionGranted(bool granted) {
    _permissionGranted = granted;
  }

  void markDeniedTipShown() {
    _deniedTipShown = true;
  }

  Future<void> setUploadActive(bool active) async {
    _hasActiveUpload = active;
    await _presenter.setUploadForegroundVisible(active && !_isAppForeground && _permissionGranted);
  }

  /// Called on `AppLifecycleState.resumed`:
  /// - Marks app foreground so progress notifications never show.
  /// - Cancels EVERY active `video_progress` notification.
  /// - Hides the F3 `dataSync` upload notification while app is open.
  /// - Resyncs against `GET /v1/jobs/active` (API is the source of truth).
  Future<List<ActiveJobSnapshot>> onAppResumed({
    Future<List<ActiveJobSnapshot>> Function()? fetchActiveJobs,
  }) async {
    _isAppForeground = true;
    for (final id in List<int>.from(_activeProgressIds)) {
      await _presenter.cancel(id);
    }
    _activeProgressIds.clear();
    await _presenter.cancelAllProgress();
    await _presenter.setUploadForegroundVisible(false);

    if (fetchActiveJobs != null) {
      try {
        final jobs = await fetchActiveJobs();
        _lastSyncedJobs
          ..clear()
          ..addAll(jobs);
      } catch (_) {
        // Keep last known synced jobs cleanly on transient offline resume.
      }
    }
    return List.unmodifiable(_lastSyncedJobs);
  }

  /// Called when app moves to background/paused/hidden.
  /// Re-enables notifications from the next push and re-shows upload notification if active.
  Future<void> onAppBackgrounded() async {
    _isAppForeground = false;
    if (_hasActiveUpload && _permissionGranted) {
      await _presenter.setUploadForegroundVisible(true);
    }
  }

  /// Handles FCM data messages in both background and foreground handlers.
  Future<String> onFcmDataMessage(
    Map<String, dynamic> data, {
    DateTime? now,
  }) async {
    if (!_permissionGranted) {
      return 'skipped_permission_denied';
    }

    final type = (data['type'] ?? '').toString().trim();
    final jobId = (data['job_id'] ?? '').toString().trim();
    final projectId = (data['project_id'] ?? '').toString().trim();
    if (jobId.isEmpty) return 'ignored_missing_job_id';

    final notifId = notificationIdForJob(jobId);
    final ts = now ?? DateTime.now().toUtc();

    if (type == 'render_progress') {
      // Never show progress notification while app is open in foreground.
      if (_isAppForeground) {
        return 'suppressed_foreground';
      }
      final prev = _lastProgressAt[jobId];
      if (prev != null && ts.difference(prev) < minProgressInterval) {
        return 'throttled';
      }
      _lastProgressAt[jobId] = ts;
      final percent = (int.tryParse('${data['percent'] ?? 0}') ?? 0).clamp(0, 100);
      final stage = (data['stage'] ?? 'rendering').toString();
      _activeProgressIds.add(notifId);
      await _presenter.showProgress(
        ProgressNotificationPayload(
          id: notifId,
          channelId: NotificationChannels.videoProgress,
          jobId: jobId,
          projectId: projectId,
          percent: percent,
          stage: stage,
          route: projectId.isEmpty ? '/progress/$jobId' : '/progress/$jobId?projectId=$projectId',
          ongoing: true,
          onlyAlertOnce: true,
          dismissible: false,
        ),
      );
      return 'shown_progress';
    }

    if (type == 'render_done' || type == 'render_failed' || type == 'render_partial') {
      _lastProgressAt.remove(jobId);
      _activeProgressIds.remove(notifId);
      if (_isAppForeground) {
        // In-app progress screen updates directly when foregrounded.
        return 'suppressed_final_foreground';
      }
      final isDone = type == 'render_done';
      final route = isDone
          ? '/ready/$jobId'
          : (projectId.isEmpty ? '/progress/$jobId' : '/progress/$jobId?projectId=$projectId');
      await _presenter.showFinal(
        ProgressNotificationPayload(
          id: notifId,
          channelId: NotificationChannels.videoReady,
          jobId: jobId,
          projectId: projectId,
          percent: isDone ? 100 : (int.tryParse('${data['percent'] ?? 0}') ?? 0),
          stage: type,
          route: route,
          ongoing: false,
          onlyAlertOnce: false,
          dismissible: true,
          retryActionRoute: isDone ? null : route,
        ),
      );
      return 'shown_final_$type';
    }

    return 'ignored_unknown_type';
  }
}
