import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reelvani_mobile/core/analytics_and_crash.dart';
import 'package:reelvani_mobile/core/consent_controller.dart';
import 'package:reelvani_mobile/core/onboarding_controller.dart';
import 'package:reelvani_mobile/core/token_store.dart';
import 'package:reelvani_mobile/features/consent/consent_sheet.dart';
import 'package:reelvani_mobile/l10n/app_localizations.dart';

class _MemStore implements SecureKeyValueStore {
  final Map<String, String> data = {};
  @override
  Future<void> delete(String key) async => data.remove(key);
  @override
  Future<String?> read(String key) async => data[key];
  @override
  Future<void> write(String key, String value) async => data[key] = value;
}

class _FakeAnalytics implements AnalyticsBackend {
  bool? enabled;
  String? userId;
  final List<({String name, Map<String, Object> params})> events = [];

  @override
  Future<void> setCollectionEnabled(bool enabled) async => this.enabled = enabled;

  @override
  Future<void> setUserId(String? hashedUserId) async => userId = hashedUserId;

  @override
  Future<void> logEvent(String name, Map<String, Object> parameters) async =>
      events.add((name: name, params: parameters));
}

class _FakeCrash implements CrashBackend {
  bool? enabled;
  String? userId;
  final Map<String, String> keys = {};
  final List<({Object error, bool fatal, String? reason})> errors = [];
  bool testCrashCalled = false;

  @override
  Future<void> setCollectionEnabled(bool enabled) async => this.enabled = enabled;

  @override
  Future<void> setUserId(String? hashedUserId) async => userId = hashedUserId;

  @override
  Future<void> setCustomKey(String key, String value) async => keys[key] = value;

  @override
  Future<void> recordError(
    Object error,
    StackTrace? stack, {
    bool fatal = false,
    String? reason,
  }) async =>
      errors.add((error: error, fatal: fatal, reason: reason));

  @override
  void triggerTestCrash() => testCrashCalled = true;
}

void main() {
  test('AnalyticsEvent allowlist matches the exact 12 required event names', () {
    expect(
      AnalyticsEvent.values.map((e) => e.wireName).toSet(),
      equals({
        'sign_in_success',
        'upload_start',
        'upload_done',
        'edit_tool_applied',
        'generate_start',
        'generate_done',
        'download',
        'share',
        'ticket_created',
        'update_prompt_shown',
        'update_tapped',
        'update_failed',
      }),
    );
  });

  test('AnalyticsService strips PII, shares hashed user id, enforces debug OFF, logs 5xx request_id', () async {
    final ab = _FakeAnalytics();
    final cb = _FakeCrash();

    // Release mode: obeys consent
    final svc = AnalyticsService(
      analyticsBackend: ab,
      crashBackend: cb,
      isDebugBuild: false,
      appVersion: '1.2.3',
      flavor: 'prod',
    );
    await svc.initKeys();
    expect(cb.keys['app_version'], '1.2.3');
    expect(cb.keys['flavor'], 'prod');
    expect(ab.enabled, isFalse);
    expect(cb.enabled, isFalse);

    await svc.setUserId('0195f3c0-user-raw-id');
    expect(ab.userId, isNotNull);
    expect(ab.userId, equals(cb.userId));
    expect(ab.userId, isNot(contains('user-raw')));

    await svc.logEvent(AnalyticsEvent.signInSuccess, parameters: {'phone': '+919876543210'});
    expect(ab.events, isEmpty); // consent still OFF

    await svc.setAnalyticsCollectionEnabled(true);
    await svc.setCrashlyticsCollectionEnabled(true);
    await svc.logEvent(
      AnalyticsEvent.share,
      parameters: {
        'platform': 'whatsapp',
        'phone': '+919876543210',
        'name': 'Meera',
        'email': 'meera@example.com',
        'business_name': 'Fresh Shop',
        'file_name': 'reel.mp4',
        'token': 'secret',
      },
    );
    expect(ab.events.single.name, 'share');
    expect(ab.events.single.params, equals({'platform': 'whatsapp'}));

    await svc.recordApi5xxNonFatal(statusCode: 503, path: '/v1/projects', requestId: 'mob-req-42');
    expect(cb.errors.single.fatal, isFalse);
    expect(cb.errors.single.reason, 'api_5xx:mob-req-42');

    // Debug mode: ALWAYS OFF even when consent toggled ON
    final debugAb = _FakeAnalytics();
    final debugCb = _FakeCrash();
    final dbg = AnalyticsService(analyticsBackend: debugAb, crashBackend: debugCb, isDebugBuild: true);
    await dbg.setAnalyticsCollectionEnabled(true);
    await dbg.setCrashlyticsCollectionEnabled(true);
    expect(dbg.effectiveAnalyticsEnabled, isFalse);
    expect(dbg.effectiveCrashEnabled, isFalse);
    dbg.triggerDebugTestCrash();
    expect(debugCb.testCrashCalled, isTrue);
  });

  testWidgets('ConsentSheet defaults both toggles OFF and saves user choice', (tester) async {
    final kv = _MemStore();
    final ab = _FakeAnalytics();
    final cb = _FakeCrash();
    final svc = AnalyticsService(analyticsBackend: ab, crashBackend: cb, isDebugBuild: false);
    final ctrl = ConsentController(store: kv, analytics: svc);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          secureKvStoreProvider.overrideWithValue(kv),
          analyticsServiceProvider.overrideWithValue(svc),
          consentControllerProvider.overrideWith((_) => ctrl),
        ],
        child: const MaterialApp(
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: ConsentSheet()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final aTile = tester.widget<SwitchListTile>(find.byKey(const Key('toggle_consent_analytics')));
    final cTile = tester.widget<SwitchListTile>(find.byKey(const Key('toggle_consent_crash')));
    expect(aTile.value, isFalse);
    expect(cTile.value, isFalse);

    await tester.tap(find.byKey(const Key('toggle_consent_analytics')));
    await tester.tap(find.byKey(const Key('btn_consent_save')));
    await tester.pumpAndSettle();

    expect(ctrl.state.decided, isTrue);
    expect(ctrl.state.analyticsEnabled, isTrue);
    expect(ctrl.state.crashReportsEnabled, isFalse);
    expect(ab.enabled, isTrue);
    expect(cb.enabled, isFalse);
  });
}
