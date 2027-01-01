import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reelvani_api/reelvani_api.dart';
import 'package:reelvani_mobile/core/account_and_help_controllers.dart';
import 'package:reelvani_mobile/core/auth_controller.dart';
import 'package:reelvani_mobile/core/auth_repository.dart';
import 'package:reelvani_mobile/core/onboarding_controller.dart';
import 'package:reelvani_mobile/core/studio_repository.dart';
import 'package:reelvani_mobile/core/telemetry.dart';
import 'package:reelvani_mobile/core/token_store.dart';
import 'package:reelvani_mobile/features/account/account_screen.dart';
import 'package:reelvani_mobile/features/gallery/gallery_screen.dart';
import 'package:reelvani_mobile/features/plans/plans_screen.dart';
import 'package:reelvani_mobile/features/studio/studio_shell_screen.dart';
import 'package:reelvani_mobile/l10n/app_localizations.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

class _MemStore implements SecureKeyValueStore {
  final Map<String, String> data = {};
  @override
  Future<void> delete(String key) async => data.remove(key);
  @override
  Future<String?> read(String key) async => data[key];
  @override
  Future<void> write(String key, String value) async => data[key] = value;
}

class _FakeAuthCtrl extends AuthController {
  _FakeAuthCtrl(TokenStore store)
      : super(
          tokenStore: store,
          authRepo: AuthRepository(dio: Dio(), tokenStore: store),
        ) {
    state = const AuthSessionState(
      isBootstrapping: false,
      introSeen: true,
      isSignedIn: true,
      hasProfile: true,
      userName: 'Siddharth',
      phoneE164: '+919876543210',
    );
  }
}

class _FakeStudioRepo extends StudioRepository {
  _FakeStudioRepo() : super(dio: Dio());

  @override
  Future<List<ProjectListItem>> listRecentProjects({String? businessId, int limit = 20}) async =>
      const [];

  @override
  Future<ETagFetchResult<List<AssetListItem>>> listAssetsWithEtag({
    String? businessId,
    String? ifNoneMatch,
    int limit = 20,
  }) async =>
      const ETagFetchResult(notModified: false, data: [], etag: '"v1"');

  @override
  Future<UsageResponse> getUsage({String? businessId}) async => UsageResponse(
        (b) => b
          ..businessId = 'b1'
          ..planCode = 'free'
          ..used = 0
          ..limit = 3
          ..resetsOn = DateTime.utc(2027, 2, 1)
          ..maxMinutesPerVideo = 3
          ..watermarkFree = false
          ..billingEnabled = false,
      );

  @override
  Future<List<SessionItem>> listSessions({String? cursor, int limit = 20}) async => const [];
}

Widget _scaledApp(Widget home, {required double textScale, required List<Override> overrides}) {
  return ProviderScope(
    overrides: overrides,
    child: MaterialApp(
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child ?? const SizedBox.shrink(),
      ),
      home: home,
    ),
  );
}

void main() {
  test('hashUserIdForTelemetry is deterministic, short, and hides raw ID', () {
    const raw = '0195f3c0-1234-7000-8000-abcdefabcdef';
    final h1 = hashUserIdForTelemetry(raw);
    final h2 = hashUserIdForTelemetry(raw);
    expect(h1, h2);
    expect(h1.length, 16);
    expect(h1, isNot(contains('0195f3c0')));
  });

  test('sanitizeTelemetryEvent scrubs phone numbers, Bearer tokens, JWTs, and OTP codes', () {
    final event = SentryEvent(
      message: SentryMessage(
        'OTP failed for +919876543210 code=482910 Bearer secret.token.xyz access_token=abc123',
      ),
      request: SentryRequest(
        headers: {
          'Authorization': 'Bearer supersecret',
          'Cookie': 'sid=xyz',
          'X-Client-Phone': '9876543210',
        },
      ),
    );
    final cleaned = sanitizeTelemetryEvent(event, Hint());
    final msg = cleaned?.message?.formatted ?? '';
    expect(msg, isNot(contains('9876543210')));
    expect(msg, isNot(contains('482910')));
    expect(msg, isNot(contains('secret.token.xyz')));
    expect(msg, isNot(contains('abc123')));
    expect(cleaned?.request?.headers['Authorization'], '[REDACTED]');
    expect(cleaned?.request?.headers['Cookie'], '[REDACTED]');
    expect(cleaned?.request?.headers['X-Client-Phone'], '[PHONE_REDACTED]');

    final crumb = sanitizeBreadcrumb(
      Breadcrumb(message: 'Calling API for +91 9876543210'),
      Hint(),
    );
    expect(crumb?.message, isNot(contains('9876543210')));
  });

  test('JSON log payload never retains raw PII after redaction', () {
    final raw = jsonEncode({'phone': '+919876543210', 'token': 'Bearer abc.def.ghi'});
    final safe = redactPiiFromText(raw);
    expect(safe, isNot(contains('9876543210')));
    expect(safe, isNot(contains('abc.def.ghi')));
  });

  testWidgets('Key screens render without overflow at 200% text scale on 390px phone', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final kv = _MemStore();
    final tokenStore = TokenStore(kv);
    final repo = _FakeStudioRepo();
    final overrides = <Override>[
      secureKvStoreProvider.overrideWithValue(kv),
      tokenStoreProvider.overrideWithValue(tokenStore),
      studioRepositoryProvider.overrideWithValue(repo),
      authControllerProvider.overrideWith((_) => _FakeAuthCtrl(tokenStore)),
    ];

    for (final screen in const [
      StudioShellScreen(),
      GalleryScreen(),
      PlansScreen(),
      AccountScreen(),
    ]) {
      await tester.pumpWidget(_scaledApp(screen, textScale: 2.0, overrides: overrides));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Overflow or error on ${screen.runtimeType} at 200% scale');
    }
  });
}
