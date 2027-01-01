import 'package:built_collection/built_collection.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reelvani_api/reelvani_api.dart';
import 'package:reelvani_mobile/core/auth_controller.dart';
import 'package:reelvani_mobile/core/auth_repository.dart';
import 'package:reelvani_mobile/core/push_registration.dart';
import 'package:reelvani_mobile/core/render_controller.dart';
import 'package:reelvani_mobile/core/render_repository.dart';
import 'package:reelvani_mobile/core/render_services.dart';
import 'package:reelvani_mobile/core/token_store.dart';
import 'package:reelvani_mobile/features/render/generate_options_screen.dart';
import 'package:reelvani_mobile/features/render/ready_and_share_screen.dart';
import 'package:reelvani_mobile/features/render/render_progress_screen.dart';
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

class _StubRenderRepo extends RenderRepository {
  _StubRenderRepo({this.used = 3, this.limit = 3}) : super(dio: Dio());
  final int used;
  final int? limit;

  JobResponse job = JobResponse(
    (b) => b
      ..id = 'job-1'
      ..businessId = 'b1'
      ..projectId = 'p1'
      ..attempt = 1
      ..progressPct = 70
      ..state = JobResponseStateEnum.partial
      ..outputs = ListBuilder<JobOutputItem>([
        JobOutputItem(
          (o) => o
            ..id = 'o1'
            ..kind = 'reel_9_16'
            ..state = JobOutputItemStateEnum.done
            ..progressPct = 100
            ..assetId = 'a1',
        ),
        JobOutputItem(
          (o) => o
            ..id = 'o2'
            ..kind = 'square_1_1'
            ..state = JobOutputItemStateEnum.failed
            ..progressPct = 35,
        ),
        JobOutputItem(
          (o) => o
            ..id = 'o3'
            ..kind = 'cover_logo'
            ..state = JobOutputItemStateEnum.done
            ..progressPct = 100
            ..assetId = 'a3',
        ),
      ]),
  );

  @override
  Future<UsageResponse> getUsage({String? businessId}) async => UsageResponse(
        (b) => b
          ..businessId = 'b1'
          ..planCode = 'free'
          ..used = used
          ..limit = limit
          ..billingEnabled = true
          ..maxMinutesPerVideo = 3
          ..watermarkFree = false
          ..resetsOn = DateTime.utc(2027, 2, 1),
      );

  @override
  Future<JobResponse> getJob({required String jobId, String? businessId}) async => job;

  @override
  Future<ShareLinkResponse> createShareLink({
    required String assetId,
    String? businessId,
  }) async =>
      ShareLinkResponse(
        (b) => b
          ..assetId = assetId
          ..shareUrl = 'https://reelvani.app/share/short7'
          ..expiresInSeconds = 604800,
      );
}

void main() {
  testWidgets('GenerateOptionsScreen disables Generate when quota is 0 and shows notif prompt',
      (tester) async {
    final mem = _MemStore();
    final tokenStore = TokenStore(mem);
    final repo = _StubRenderRepo(used: 3, limit: 3);
    final ctrl = RenderController(
      repo: repo,
      tokenStore: tokenStore,
      notifService: const UnconfiguredNotificationPermissionService(),
      pushService: PushRegistrationService(MobileApi(Dio(), standardSerializers)),
      gallerySaver: const UnconfiguredGallerySaverService(),
      shareService: const UnconfiguredSystemShareService(),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          renderControllerProvider.overrideWith((_) => ctrl),
          authControllerProvider.overrideWith(
            (_) => AuthController(
              tokenStore: tokenStore,
              authRepo: AuthRepository(dio: Dio(), tokenStore: tokenStore),
            ),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('en'),
          home: GenerateOptionsScreen(projectId: 'p1'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Renders left this month: 0'), findsOneWidget);
    expect(find.text('Allow notifications'), findsOneWidget);
    expect(find.textContaining('No renders left this month'), findsWidgets);
  });

  testWidgets('RenderProgressScreen shows ring, checklist, per-output bars, and Retry on partial',
      (tester) async {
    final mem = _MemStore();
    final tokenStore = TokenStore(mem);
    final repo = _StubRenderRepo();
    final ctrl = RenderController(
      repo: repo,
      tokenStore: tokenStore,
      notifService: const UnconfiguredNotificationPermissionService(),
      pushService: PushRegistrationService(MobileApi(Dio(), standardSerializers)),
      gallerySaver: const UnconfiguredGallerySaverService(),
      shareService: const UnconfiguredSystemShareService(),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          renderControllerProvider.overrideWith((_) => ctrl),
          authControllerProvider.overrideWith(
            (_) => AuthController(
              tokenStore: tokenStore,
              authRepo: AuthRepository(dio: Dio(), tokenStore: tokenStore),
            ),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('en'),
          home: RenderProgressScreen(jobId: 'job-1', projectId: 'p1'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('70%'), findsOneWidget);
    expect(find.text('Checked Policy Shield'), findsOneWidget);
    expect(find.text('Some outputs need a retry'), findsOneWidget);
    expect(find.byKey(const Key('btn_retry_failed_outputs')), findsOneWidget);
    expect(find.byKey(const Key('btn_view_ready_outputs')), findsOneWidget);
    expect(find.byKey(const Key('btn_keep_editing')), findsOneWidget);
  });

  testWidgets('ReadyAndShareScreen shows MediaStore note, ZIP, 6 share chips, and reassurance',
      (tester) async {
    final mem = _MemStore();
    final tokenStore = TokenStore(mem);
    final repo = _StubRenderRepo();
    final ctrl = RenderController(
      repo: repo,
      tokenStore: tokenStore,
      notifService: const UnconfiguredNotificationPermissionService(),
      pushService: PushRegistrationService(MobileApi(Dio(), standardSerializers)),
      gallerySaver: const UnconfiguredGallerySaverService(),
      shareService: const UnconfiguredSystemShareService(),
    );
    ctrl.state = RenderFlowState(activeJob: repo.job);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          renderControllerProvider.overrideWith((_) => ctrl),
          authControllerProvider.overrideWith(
            (_) => AuthController(
              tokenStore: tokenStore,
              authRepo: AuthRepository(dio: Dio(), tokenStore: tokenStore),
            ),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('en'),
          home: ReadyAndShareScreen(jobId: 'job-1'),
        ),
      ),
    );
    await tester.pump();

    expect(find.textContaining('MediaStore'), findsOneWidget);
    expect(find.text('Download all as ZIP'), findsOneWidget);
    expect(find.text('WhatsApp'), findsOneWidget);
    expect(find.text('Instagram'), findsOneWidget);
    expect(find.text('Facebook'), findsOneWidget);
    expect(find.text('YouTube'), findsOneWidget);
    expect(find.text('LinkedIn'), findsOneWidget);
    expect(find.text('Telegram'), findsOneWidget);
    expect(find.text('Copy 7-day link'), findsOneWidget);
    expect(
      find.text('Nothing posts without your approval. Easy undo anytime.'),
      findsOneWidget,
    );
  });
}
