import 'package:flutter_test/flutter_test.dart';
import 'package:reelvani_mobile/core/background_notifications.dart';

class _FakePresenter implements LocalNotificationPresenter {
  List<AndroidChannelSpec> createdChannels = const [];
  final List<ProgressNotificationPayload> progressShown = [];
  final List<ProgressNotificationPayload> finalShown = [];
  final List<int> cancelledIds = [];
  int cancelAllCount = 0;
  final List<bool> uploadVisibleHistory = [];

  @override
  Future<void> createChannels(List<AndroidChannelSpec> channels) async {
    createdChannels = channels;
  }

  @override
  Future<void> showProgress(ProgressNotificationPayload payload) async {
    progressShown.add(payload);
  }

  @override
  Future<void> showFinal(ProgressNotificationPayload payload) async {
    finalShown.add(payload);
  }

  @override
  Future<void> cancel(int notificationId) async {
    cancelledIds.add(notificationId);
  }

  @override
  Future<void> cancelAllProgress() async {
    cancelAllCount += 1;
  }

  @override
  Future<void> setUploadForegroundVisible(bool visible) async {
    uploadVisibleHistory.add(visible);
  }
}

void main() {
  test('Channel specs match startup contract (video_progress, video_ready, app_updates)', () async {
    final presenter = _FakePresenter();
    final sm = BackgroundNotificationStateMachine(presenter: presenter);
    await sm.initializeChannels();

    expect(presenter.createdChannels.length, 3);
    final prog = presenter.createdChannels.firstWhere((c) => c.id == 'video_progress');
    expect(prog.importance, NotificationImportanceLevel.low);
    expect(prog.playSound, isFalse);
    expect(prog.enableVibration, isFalse);
    expect(prog.onlyAlertOnce, isTrue);
    expect(prog.ongoingByDefault, isTrue);

    final ready = presenter.createdChannels.firstWhere((c) => c.id == 'video_ready');
    expect(ready.importance, NotificationImportanceLevel.high);

    final updates = presenter.createdChannels.firstWhere((c) => c.id == 'app_updates');
    expect(updates.importance, NotificationImportanceLevel.defaultLevel);
  });

  test('State machine: background shows progress, resume cancels all & calls GET /v1/jobs/active', () async {
    final presenter = _FakePresenter();
    final sm = BackgroundNotificationStateMachine(presenter: presenter, isAppForeground: true);

    // Foreground: NEVER show progress notification.
    final rFg = await sm.onFcmDataMessage({
      'type': 'render_progress',
      'job_id': 'job-1',
      'project_id': 'proj-1',
      'percent': '20',
      'stage': 'rendering',
    });
    expect(rFg, 'suppressed_foreground');
    expect(presenter.progressShown, isEmpty);

    // Move to background: next push shows ONE ongoing determinate progress notification.
    await sm.onAppBackgrounded();
    final t0 = DateTime.utc(2027, 1, 1, 12, 0, 0);
    final rBg = await sm.onFcmDataMessage(
      {
        'type': 'render_progress',
        'job_id': 'job-1',
        'project_id': 'proj-1',
        'percent': '35',
        'stage': 'rendering_reel',
      },
      now: t0,
    );
    expect(rBg, 'shown_progress');
    expect(presenter.progressShown.length, 1);
    final firstNotif = presenter.progressShown.single;
    expect(firstNotif.id, notificationIdForJob('job-1'));
    expect(firstNotif.ongoing, isTrue);
    expect(firstNotif.onlyAlertOnce, isTrue);
    expect(firstNotif.percent, 35);

    // Resume: cancels every progress notification and resyncs from API.
    var apiCalled = false;
    final synced = await sm.onAppResumed(
      fetchActiveJobs: () async {
        apiCalled = true;
        return const [
          ActiveJobSnapshot(
            jobId: 'job-1',
            projectId: 'proj-1',
            state: 'running',
            percent: 62,
            stage: 'rendering_reel',
          ),
        ];
      },
    );
    expect(apiCalled, isTrue);
    expect(synced.single.percent, 62);
    expect(presenter.cancelledIds, contains(notificationIdForJob('job-1')));
    expect(presenter.cancelAllCount, 1);
    expect(sm.activeProgressNotificationIds, isEmpty);

    // Background again while job still running: next push shows notification again.
    await sm.onAppBackgrounded();
    final rBg2 = await sm.onFcmDataMessage(
      {
        'type': 'render_progress',
        'job_id': 'job-1',
        'project_id': 'proj-1',
        'percent': '70',
        'stage': 'rendering_reel',
      },
      now: t0.add(const Duration(seconds: 10)),
    );
    expect(rBg2, 'shown_progress');
    expect(presenter.progressShown.length, 2);
  });

  test('Throttling updates progress at most once every 5 seconds and replaces on final', () async {
    final presenter = _FakePresenter();
    final sm = BackgroundNotificationStateMachine(presenter: presenter, isAppForeground: false);
    final t0 = DateTime.utc(2027, 1, 1, 12, 0, 0);

    expect(
      await sm.onFcmDataMessage({'type': 'render_progress', 'job_id': 'j2', 'project_id': 'p2', 'percent': '10'}, now: t0),
      'shown_progress',
    );
    expect(
      await sm.onFcmDataMessage(
        {'type': 'render_progress', 'job_id': 'j2', 'project_id': 'p2', 'percent': '25'},
        now: t0.add(const Duration(seconds: 3)),
      ),
      'throttled',
    );
    expect(
      await sm.onFcmDataMessage(
        {'type': 'render_progress', 'job_id': 'j2', 'project_id': 'p2', 'percent': '40'},
        now: t0.add(const Duration(seconds: 5)),
      ),
      'shown_progress',
    );
    expect(presenter.progressShown.length, 2);

    // Done replaces with dismissible notification opening Ready screen.
    expect(
      await sm.onFcmDataMessage({'type': 'render_done', 'job_id': 'j2', 'project_id': 'p2'}),
      'shown_final_render_done',
    );
    expect(presenter.finalShown.single.id, notificationIdForJob('j2'));
    expect(presenter.finalShown.single.dismissible, isTrue);
    expect(presenter.finalShown.single.ongoing, isFalse);
    expect(presenter.finalShown.single.route, '/ready/j2');
    expect(presenter.finalShown.single.retryActionRoute, isNull);

    // Partial/failed include Retry action opening the project/progress route.
    expect(
      await sm.onFcmDataMessage({'type': 'render_partial', 'job_id': 'j3', 'project_id': 'p3'}),
      'shown_final_render_partial',
    );
    expect(presenter.finalShown.last.retryActionRoute, '/progress/j3?projectId=p3');
  });

  test('Permission denied skips notifications, shows one-time tip, and hides upload notif when foreground', () async {
    final presenter = _FakePresenter();
    final sm = BackgroundNotificationStateMachine(
      presenter: presenter,
      isAppForeground: false,
      permissionGranted: false,
    );

    expect(sm.shouldShowDeniedTip, isTrue);
    sm.markDeniedTipShown();
    expect(sm.shouldShowDeniedTip, isFalse);

    final res = await sm.onFcmDataMessage({
      'type': 'render_progress',
      'job_id': 'j4',
      'project_id': 'p4',
      'percent': '50',
    });
    expect(res, 'skipped_permission_denied');
    expect(presenter.progressShown, isEmpty);

    // Upload foreground notification gate (item 7)
    sm.setPermissionGranted(true);
    await sm.setUploadActive(true);
    expect(presenter.uploadVisibleHistory.last, isTrue);
    await sm.onAppResumed();
    expect(presenter.uploadVisibleHistory.last, isFalse);
    await sm.onAppBackgrounded();
    expect(presenter.uploadVisibleHistory.last, isTrue);
  });
}
