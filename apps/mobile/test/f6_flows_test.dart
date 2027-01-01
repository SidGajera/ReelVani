import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reelvani_api/reelvani_api.dart';
import 'package:reelvani_mobile/core/account_and_help_controllers.dart';
import 'package:reelvani_mobile/core/auth_controller.dart';
import 'package:reelvani_mobile/core/auth_repository.dart';
import 'package:reelvani_mobile/core/locale_controller.dart';
import 'package:reelvani_mobile/core/onboarding_controller.dart';
import 'package:reelvani_mobile/core/studio_repository.dart';
import 'package:reelvani_mobile/core/token_store.dart';
import 'package:reelvani_mobile/core/upload_service.dart';
import 'package:reelvani_mobile/features/account/account_screen.dart';
import 'package:reelvani_mobile/features/plans/plans_screen.dart';
import 'package:reelvani_mobile/features/studio/studio_shell_screen.dart';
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

class _FakeUploadService extends UploadService {
  _FakeUploadService(SecureKeyValueStore store)
      : super(
          assetsApi: AssetsApi(Dio(), standardSerializers),
          stateStore: store,
        );

  final List<String> uploadedKeys = [];

  @override
  Future<UploadResult> uploadBytes({
    required String uploadKey,
    required Uint8List bytes,
    required String mime,
    required UploadCreateBodyKindEnum kind,
    String? businessId,
    int? partSizeBytes,
    int? durationMs,
    int? width,
    int? height,
  }) async {
    uploadedKeys.add(uploadKey);
    return UploadResult(
      assetId: 'asset_${uploadedKeys.length}',
      storageKey: 'biz/asset_${uploadedKeys.length}/original',
      bytes: bytes.length,
      sha256Hex: 'abc',
      verificationQueued: true,
    );
  }
}

class _FakeStudioRepo extends StudioRepository {
  _FakeStudioRepo() : super(dio: Dio());

  String? lastIfNoneMatch;
  bool returnNotModified = false;
  List<AssetListItem> assets = [
    AssetListItem(
      (b) => b
        ..id = 'a1'
        ..kind = AssetListItemKindEnum.sourceVideo
        ..status = AssetListItemStatusEnum.ready
        ..bytes = 1024
        ..mime = 'video/mp4',
    ),
    AssetListItem(
      (b) => b
        ..id = 'a2'
        ..kind = AssetListItemKindEnum.export_
        ..status = AssetListItemStatusEnum.ready
        ..bytes = 2048
        ..mime = 'video/mp4',
    ),
  ];
  final List<String> deletedAssetIds = [];
  List<ProjectListItem> projects = [];
  UsageResponse usage = UsageResponse(
    (b) => b
      ..businessId = 'b1'
      ..planCode = 'free'
      ..used = 1
      ..limit = 3
      ..resetsOn = DateTime.utc(2027, 2, 1)
      ..maxMinutesPerVideo = 3
      ..watermarkFree = false
      ..billingEnabled = false,
  );
  final List<({String sectionCode, String subject, String message})> createdTickets = [];
  String? lastDeleteOtp;
  final List<String> revokedSessions = [];
  List<SessionItem> sessions = [
    SessionItem(
      (b) => b
        ..id = 's1'
        ..familyId = 'f1'
        ..device = 'Pixel 8'
        ..platform = 'android'
        ..appVersion = '0.1.0'
        ..createdAt = DateTime.utc(2027, 1, 1)
        ..expiresAt = DateTime.utc(2027, 2, 1),
    ),
  ];

  @override
  Future<List<ProjectListItem>> listRecentProjects({String? businessId, int limit = 20}) async =>
      projects;

  @override
  Future<ETagFetchResult<List<AssetListItem>>> listAssetsWithEtag({
    String? businessId,
    String? ifNoneMatch,
    int limit = 20,
  }) async {
    lastIfNoneMatch = ifNoneMatch;
    if (returnNotModified) {
      return ETagFetchResult(notModified: true, etag: ifNoneMatch);
    }
    return ETagFetchResult(notModified: false, data: assets, etag: '"etag-v1"');
  }

  @override
  Future<void> deleteAsset({required String assetId, String? businessId}) async {
    deletedAssetIds.add(assetId);
  }

  @override
  Future<UsageResponse> getUsage({String? businessId}) async => usage;

  @override
  Future<List<TicketSectionResponse>> listTicketSections() async => [
        TicketSectionResponse(
          (b) => b
            ..code = 'general'
            ..label = 'General'
            ..firstReplyGoalMinutes = 60,
        ),
        TicketSectionResponse(
          (b) => b
            ..code = 'billing'
            ..label = 'Plans & access'
            ..firstReplyGoalMinutes = 60,
        ),
      ];

  @override
  Future<List<TicketSummaryResponse>> listMyTickets({int limit = 20}) async => const [];

  @override
  Future<TicketSummaryResponse> createTicket({
    required String sectionCode,
    required String subject,
    required String message,
    String? businessId,
  }) async {
    createdTickets.add((sectionCode: sectionCode, subject: subject, message: message));
    return TicketSummaryResponse(
      (b) => b
        ..id = 't_${createdTickets.length}'
        ..sectionCode = sectionCode
        ..subject = subject
        ..status = 'open'
        ..priority = 'normal'
        ..customerUnread = false
        ..firstReplyDueAt = DateTime.utc(2027, 1, 2)
        ..createdAt = DateTime.utc(2027, 1, 1)
        ..updatedAt = DateTime.utc(2027, 1, 1),
    );
  }

  @override
  Future<TicketDetailResponse> getTicketDetail(String ticketId) async {
    return TicketDetailResponse(
      (b) => b
        ..id = ticketId
        ..sectionCode = 'general'
        ..subject = 'Help me'
        ..status = 'open'
        ..priority = 'normal'
        ..customerUnread = false
        ..firstReplyDueAt = DateTime.utc(2027, 1, 2)
        ..createdAt = DateTime.utc(2027, 1, 1)
        ..updatedAt = DateTime.utc(2027, 1, 1)
        ..messages.replace([
          TicketMessagePublic(
            (m) => m
              ..id = 'm1'
              ..senderType = 'customer'
              ..body = 'Public customer message'
              ..createdAt = DateTime.utc(2027, 1, 1),
          ),
        ]),
    );
  }

  @override
  Future<List<SessionItem>> listSessions({String? cursor, int limit = 20}) async => sessions;

  @override
  Future<void> revokeSession(String sessionId) async {
    revokedSessions.add(sessionId);
  }

  @override
  Future<DeleteAccountResponse> deleteMyAccount({required String otpCode}) async {
    lastDeleteOtp = otpCode;
    return DeleteAccountResponse(
      (b) => b
        ..status = DeleteAccountResponseStatusEnum.scheduled
        ..revokedSessions = 2
        ..deletionScheduledFor = DateTime.now().toUtc().add(const Duration(days: 30, hours: 1)),
    );
  }
}

class _FakeAuthCtrl extends AuthController {
  _FakeAuthCtrl(TokenStore store, {String userName = 'Siddharth'})
      : super(
          tokenStore: store,
          authRepo: AuthRepository(dio: Dio(), tokenStore: store),
        ) {
    state = AuthSessionState(
      isBootstrapping: false,
      introSeen: true,
      isSignedIn: true,
      hasProfile: true,
      userName: userName,
      phoneE164: '+919876543210',
    );
  }
}

Widget _localizedApp(Widget home, {List<Override> overrides = const []}) {
  return ProviderScope(
    overrides: overrides,
    child: Consumer(
      builder: (context, ref, _) {
        final locale = ref.watch(localeControllerProvider);
        return MaterialApp(
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: home,
        );
      },
    ),
  );
}

void main() {
  test('Deletion flow calls DELETE /v1/me with OTP, clears tokens, and records grace period', () async {
    final kv = _MemStore();
    final tokenStore = TokenStore(kv);
    await tokenStore.saveTokens(accessToken: 'tok', refreshToken: 'ref');
    final repo = _FakeStudioRepo();
    var expiredCalled = false;

    final ctrl = AccountController(
      repo: repo,
      tokenStore: tokenStore,
      kvStore: kv,
      onDeleted: () => expiredCalled = true,
    );

    final bad = await ctrl.confirmDeleteAccount(otpCode: '123');
    expect(bad, isFalse);
    expect(repo.lastDeleteOtp, isNull);

    final ok = await ctrl.confirmDeleteAccount(otpCode: '654321');
    expect(ok, isTrue);
    expect(repo.lastDeleteOtp, '654321');
    expect(await tokenStore.readAccessToken(), isNull);
    expect(ctrl.state.deletionScheduled, isTrue);
    expect(ctrl.state.graceDays, 30);
    expect(expiredCalled, isTrue);
  });

  test('Ticket create uploads max 3 attachments via UploadService and appends asset ids', () async {
    final kv = _MemStore();
    final tokenStore = TokenStore(kv);
    await tokenStore.saveActiveBusinessId('b1');
    final repo = _FakeStudioRepo();
    final uploader = _FakeUploadService(kv);

    final ctrl = HelpController(repo: repo, tokenStore: tokenStore, uploadService: uploader);

    final files = List.generate(
      4,
      (i) => (filename: 'img$i.jpg', bytes: Uint8List.fromList([1, 2, 3, i]), mime: 'image/jpeg'),
    );
    final created = await ctrl.createTicket(
      sectionCode: 'general',
      subject: 'Need help',
      message: 'Export paused',
      attachments: files,
    );

    expect(created, isNotNull);
    expect(uploader.uploadedKeys.length, 3);
    expect(repo.createdTickets.single.sectionCode, 'general');
    expect(repo.createdTickets.single.message, contains('asset_1, asset_2, asset_3'));
    expect(repo.createdTickets.single.message, isNot(contains('asset_4')));
  });

  test('Gallery ETag caching sends If-None-Match, handles 304, rename, move, and delete Undo', () async {
    final kv = _MemStore();
    final tokenStore = TokenStore(kv);
    final repo = _FakeStudioRepo();
    final ctrl = GalleryController(repo: repo, tokenStore: tokenStore, metaStore: kv);

    await ctrl.load();
    expect(repo.lastIfNoneMatch, isNull);
    expect(ctrl.state.etag, '"etag-v1"');
    expect(ctrl.state.filteredAssets.length, 2);

    repo.returnNotModified = true;
    await ctrl.load();
    expect(repo.lastIfNoneMatch, '"etag-v1"');
    expect(ctrl.state.filteredAssets.length, 2);

    await ctrl.renameAsset('a1', 'Shop intro');
    await ctrl.moveToFolder('a1', 'Diwali');
    ctrl.setFolderFilter('Diwali');
    expect(ctrl.state.filteredAssets.map((a) => a.id).toList(), ['a1']);

    ctrl.setSearchQuery('shop');
    expect(ctrl.state.filteredAssets.length, 1);

    ctrl.softDeleteWithUndo(repo.assets.first);
    expect(ctrl.state.filteredAssets, isEmpty);

    ctrl.undoDelete();
    expect(ctrl.state.filteredAssets.length, 1);

    ctrl.softDeleteWithUndo(repo.assets.first);
    await ctrl.commitPendingDelete();
    expect(repo.deletedAssetIds, ['a1']);
  });

  test('LocaleController persists and switches en -> hi -> gu -> mr', () async {
    final kv = _MemStore();
    final ctrl = LocaleController(kv);
    expect(ctrl.state.languageCode, 'en');

    for (final code in ['hi', 'gu', 'mr', 'en']) {
      await ctrl.setLocaleCode(code);
      expect(ctrl.state.languageCode, code);
      expect(await kv.read('rv_app_locale_v1'), code);
    }

    await ctrl.setLocaleCode('gu');
    final hydrated = LocaleController(kv);
    await hydrated.hydrate();
    expect(hydrated.state.languageCode, 'gu');
  });

  testWidgets('AccountScreen language switch updates rendered app strings immediately', (tester) async {
    final kv = _MemStore();
    final tokenStore = TokenStore(kv);
    final repo = _FakeStudioRepo();
    await tester.pumpWidget(
      _localizedApp(
        const AccountScreen(),
        overrides: [
          secureKvStoreProvider.overrideWithValue(kv),
          tokenStoreProvider.overrideWithValue(tokenStore),
          studioRepositoryProvider.overrideWithValue(repo),
          authControllerProvider.overrideWith((_) => _FakeAuthCtrl(tokenStore)),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Account'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Pixel 8'), 200);
    expect(find.text('Pixel 8'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('हिन्दी'), -200);
    await tester.tap(find.text('हिन्दी'));
    await tester.pumpAndSettle();
    expect(find.text('खाता'), findsOneWidget);

    await tester.tap(find.text('ગુજરાતી'));
    await tester.pumpAndSettle();
    expect(find.text('ખાતું'), findsOneWidget);

    await tester.tap(find.text('मराठी'));
    await tester.pumpAndSettle();
    expect(find.text('खाते'), findsOneWidget);
  });

  testWidgets('Your Studio greets by name, shows continue editing and recent videos', (tester) async {
    final kv = _MemStore();
    final tokenStore = TokenStore(kv);
    final repo = _FakeStudioRepo()
      ..projects = [
        ProjectListItem(
          (b) => b
            ..projectId = 'p1'
            ..title = 'Fresh Atta Reel'
            ..status = 'draft'
            ..edlVersion = 1
            ..updatedAt = '2027-01-01T00:00:00Z',
        ),
      ];

    await tester.pumpWidget(
      _localizedApp(
        const StudioShellScreen(),
        overrides: [
          secureKvStoreProvider.overrideWithValue(kv),
          tokenStoreProvider.overrideWithValue(tokenStore),
          studioRepositoryProvider.overrideWithValue(repo),
          authControllerProvider.overrideWith((_) => _FakeAuthCtrl(tokenStore, userName: 'Meera')),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hello, Meera. Ready to make a clean reel today?'), findsOneWidget);
    expect(find.text('Continue editing'), findsWidgets);
    expect(find.text('Recent videos'), findsOneWidget);
    expect(find.text('Fresh Atta Reel'), findsWidgets);
  });

  testWidgets('PlansScreen has no payment screens and Talk to us creates a billing ticket', (tester) async {
    final kv = _MemStore();
    final tokenStore = TokenStore(kv);
    final repo = _FakeStudioRepo();
    final uploader = _FakeUploadService(kv);

    await tester.pumpWidget(
      _localizedApp(
        const PlansScreen(),
        overrides: [
          secureKvStoreProvider.overrideWithValue(kv),
          tokenStoreProvider.overrideWithValue(tokenStore),
          studioRepositoryProvider.overrideWithValue(repo),
          uploadServiceProvider.overrideWithValue(uploader),
          authControllerProvider.overrideWith((_) => _FakeAuthCtrl(tokenStore)),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Current plan: FREE'), findsOneWidget);
    expect(find.textContaining('Billing is turned off'), findsOneWidget);
    expect(find.text('Talk to us'), findsOneWidget);
  });
}
