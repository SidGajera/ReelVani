import 'package:flutter_test/flutter_test.dart';
import 'package:reelvani_mobile/core/analytics_and_crash.dart';
import 'package:reelvani_mobile/core/in_app_update_controller.dart';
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

class _FakePlay implements PlayUpdateGateway {
  PlayUpdateInfo info = const PlayUpdateInfo(
    installedFromPlay: true,
    updateAvailable: false,
  );
  PlayUpdateResult immediateResult = PlayUpdateResult.ok;
  PlayUpdateResult flexibleResult = PlayUpdateResult.ok;
  PlayUpdateResult completeResult = PlayUpdateResult.ok;
  int checkCount = 0;

  @override
  Future<PlayUpdateInfo> checkForUpdate() async {
    checkCount += 1;
    return info;
  }

  @override
  Future<PlayUpdateResult> performImmediateUpdate() async => immediateResult;

  @override
  Future<PlayUpdateResult> startFlexibleUpdate() async => flexibleResult;

  @override
  Future<PlayUpdateResult> completeUpdate() async => completeResult;
}

class _FakeAnalytics implements AnalyticsBackend {
  final List<({String name, Map<String, Object> params})> events = [];
  @override
  Future<void> setCollectionEnabled(bool enabled) async {}
  @override
  Future<void> setUserId(String? hashedUserId) async {}
  @override
  Future<void> logEvent(String name, Map<String, Object> parameters) async =>
      events.add((name: name, params: parameters));
}

void main() {
  test('Required update uses IMMEDIATE flow, keeps blocking on cancel, and logs analytics', () async {
    final play = _FakePlay()
      ..info = const PlayUpdateInfo(
        installedFromPlay: true,
        updateAvailable: true,
        immediateAllowed: true,
      )
      ..immediateResult = PlayUpdateResult.cancelled;
    final store = _MemStore();
    final ab = _FakeAnalytics();
    final analytics = AnalyticsService(analyticsBackend: ab, isDebugBuild: false);
    await analytics.setAnalyticsCollectionEnabled(true);

    final ctrl = InAppUpdateController(
      playGateway: play,
      fetchAppConfig: () async => const RemoteAppConfig(
        minAppVersion: '1.2.0',
        latestAppVersion: '1.2.0',
        updateUrl: 'https://play.google.com/store/apps/details?id=com.gajera.reelvani',
      ),
      openExternalUrl: (_) async => true,
      store: store,
      analytics: analytics,
      currentVersion: '1.0.0',
      isDebugBuild: false,
    );

    final d = await ctrl.check(now: DateTime.utc(2027, 1, 1, 12));
    expect(d, UpdateDecision.immediateRequired);
    await ctrl.startUpdate();
    expect(ctrl.state.decision, UpdateDecision.immediateRequired); // still blocked on cancel
    expect(ctrl.state.errorKind, UpdateErrorKind.cancelled);
    expect(
      ab.events.map((e) => e.name).toList(),
      ['update_prompt_shown', 'update_tapped', 'update_failed'],
    );
  });

  test('Optional flexible update waits 2 days, honors 24h dismiss, and throttles checks to 6h', () async {
    final play = _FakePlay()
      ..info = const PlayUpdateInfo(
        installedFromPlay: true,
        updateAvailable: true,
        flexibleAllowed: true,
        stalenessDays: 0,
      );
    final store = _MemStore();
    final analytics = AnalyticsService(isDebugBuild: false);
    final t0 = DateTime.utc(2027, 1, 1, 10);

    final ctrl = InAppUpdateController(
      playGateway: play,
      fetchAppConfig: () async => const RemoteAppConfig(
        minAppVersion: '1.0.0',
        latestAppVersion: '1.1.0',
        updateUrl: 'https://play.google.com/store/apps/details?id=com.gajera.reelvani',
      ),
      openExternalUrl: (_) async => true,
      store: store,
      analytics: analytics,
      currentVersion: '1.0.0',
      isDebugBuild: false,
    );

    // Day 0 -> hidden (not yet 2 days old)
    expect(await ctrl.check(now: t0), UpdateDecision.none);
    // 2 hours later -> throttled (no second checkForUpdate call)
    expect(await ctrl.check(now: t0.add(const Duration(hours: 2))), UpdateDecision.none);
    expect(play.checkCount, 1);

    // 2 days later -> shown
    expect(await ctrl.check(now: t0.add(const Duration(days: 2, hours: 1))), UpdateDecision.flexibleAvailable);
    expect(play.checkCount, 2);

    // Dismissed -> hidden for 24h
    await ctrl.dismissFlexible(now: t0.add(const Duration(days: 2, hours: 1)));
    expect(
      await ctrl.check(now: t0.add(const Duration(days: 2, hours: 12))),
      UpdateDecision.none,
    );

    // After 24h -> shown again and completes update
    expect(
      await ctrl.check(now: t0.add(const Duration(days: 3, hours: 2))),
      UpdateDecision.flexibleAvailable,
    );
    await ctrl.startUpdate();
    expect(ctrl.state.decision, UpdateDecision.flexibleReadyToRestart);
    await ctrl.restartToCompleteUpdate();
    expect(ctrl.state.decision, UpdateDecision.none);
  });

  test('Not from Play / debug build falls back to Play Store URL and sets debug notice', () async {
    String? openedUrl;
    final play = _FakePlay()
      ..info = const PlayUpdateInfo(installedFromPlay: false, updateAvailable: false);
    final ctrl = InAppUpdateController(
      playGateway: play,
      fetchAppConfig: () async => const RemoteAppConfig(
        minAppVersion: '2.0.0',
        latestAppVersion: '2.0.0',
        updateUrl: 'https://play.google.com/store/apps/details?id=com.gajera.reelvani',
      ),
      openExternalUrl: (u) async {
        openedUrl = u;
        return true;
      },
      store: _MemStore(),
      analytics: AnalyticsService(isDebugBuild: true),
      currentVersion: '1.0.0',
      isDebugBuild: true,
    );

    expect(await ctrl.check(), UpdateDecision.fallbackPlayLink);
    expect(ctrl.state.debugOnlyPlayNotice, isTrue);
    await ctrl.startUpdate();
    expect(openedUrl, 'https://play.google.com/store/apps/details?id=com.gajera.reelvani');
  });

  test('Error mapping handles noSpace and noNetwork cleanly', () async {
    final play = _FakePlay()
      ..info = const PlayUpdateInfo(
        installedFromPlay: true,
        updateAvailable: true,
        immediateAllowed: true,
      )
      ..immediateResult = PlayUpdateResult.noSpace;
    final ctrl = InAppUpdateController(
      playGateway: play,
      fetchAppConfig: () async => const RemoteAppConfig(
        minAppVersion: '2.0.0',
        latestAppVersion: '2.0.0',
        updateUrl: 'https://play.google.com/store/apps/details?id=com.gajera.reelvani',
      ),
      openExternalUrl: (_) async => true,
      store: _MemStore(),
      analytics: AnalyticsService(isDebugBuild: false),
      currentVersion: '1.0.0',
      isDebugBuild: false,
    );
    await ctrl.check();
    await ctrl.startUpdate();
    expect(ctrl.state.errorKind, UpdateErrorKind.noSpace);

    play.immediateResult = PlayUpdateResult.noNetwork;
    await ctrl.startUpdate();
    expect(ctrl.state.errorKind, UpdateErrorKind.noNetwork);
  });
}
