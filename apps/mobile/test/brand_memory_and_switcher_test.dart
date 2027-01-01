import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reelvani_api/reelvani_api.dart';
import 'package:reelvani_mobile/core/auth_controller.dart';
import 'package:reelvani_mobile/core/auth_repository.dart';
import 'package:reelvani_mobile/core/draft_store.dart';
import 'package:reelvani_mobile/core/logo_picker.dart';
import 'package:reelvani_mobile/core/onboarding_controller.dart';
import 'package:reelvani_mobile/core/onboarding_repository.dart';
import 'package:reelvani_mobile/core/token_store.dart';
import 'package:reelvani_mobile/core/upload_service.dart';
import 'package:reelvani_mobile/features/onboarding/brand_memory_screen.dart';
import 'package:reelvani_mobile/features/onboarding/business_switcher_sheet.dart';
import 'package:reelvani_mobile/features/onboarding/logo_step_screen.dart';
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

class _FnAdapter implements HttpClientAdapter {
  _FnAdapter(this.handler);
  final Future<ResponseBody> Function(RequestOptions options) handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) =>
      handler(options);

  @override
  void close({bool force = false}) {}
}

class _FakeLogoPicker implements LogoPickerService {
  @override
  Future<PickedLogo?> pickAndCropSquare(LogoSource source) async {
    return PickedLogo(
      bytes: Uint8List.fromList([137, 80, 78, 71, 13, 10, 26, 10]),
      mime: 'image/png',
      filename: 'logo.png',
      dominantHex: '#EA580C',
    );
  }
}

class _SeededOnboardingRepo extends OnboardingRepository {
  _SeededOnboardingRepo() : super(dio: Dio());

  List<BrandMemoryItem>? lastSavedMemory;
  String? lastLogoTint;

  final biz1 = BusinessResponse(
    (b) => b
      ..id = 'b1'
      ..name = 'Gajera Oil Mill'
      ..brandTintHex = '#059669'
      ..languageDefault = BusinessResponseLanguageDefaultEnum.gu,
  );
  final biz2 = BusinessResponse(
    (b) => b
      ..id = 'b2'
      ..name = 'Kesar Grain Mart'
      ..brandTintHex = '#6D28D9'
      ..languageDefault = BusinessResponseLanguageDefaultEnum.hi,
  );

  @override
  Future<ProfileResponse> getProfile() async => ProfileResponse(
        (b) => b
          ..id = 'u1'
          ..firstName = 'Ravi'
          ..phoneE164 = '+919876543210'
          ..language = ProfileResponseLanguageEnum.gu,
      );

  @override
  Future<List<BusinessResponse>> listBusinesses() async => [biz1, biz2];

  @override
  Future<List<BrandMemoryItem>> getBrandMemory({required String businessId}) async {
    if (businessId == 'b1') {
      return [
        OnboardingRepository.makeMemoryItem(key: 'tone', value: {'value': 'warm'}),
        OnboardingRepository.makeMemoryItem(
          key: 'caption_style',
          value: {'preset': 'clean_bottom'},
        ),
        OnboardingRepository.makeMemoryItem(
          key: 'rule_never_blame_customers',
          value: {'text': 'Never blame customers'},
          locked: true,
        ),
      ];
    }
    return [
      OnboardingRepository.makeMemoryItem(key: 'tone', value: {'value': 'professional'}),
      OnboardingRepository.makeMemoryItem(
        key: 'caption_style',
        value: {'preset': 'crisp_card'},
      ),
      OnboardingRepository.makeMemoryItem(
        key: 'rule_never_blame_customers',
        value: {'text': 'Never blame customers'},
        locked: true,
      ),
    ];
  }

  @override
  Future<List<BrandMemoryItem>> putBrandMemory({
    required String businessId,
    required List<BrandMemoryItem> items,
  }) async {
    lastSavedMemory = items;
    return items;
  }

  @override
  Future<LogoUploadContractResponse> registerLogoContract({
    required String businessId,
    required int bytes,
    required String mime,
    required String sha256Hex,
    String? dominantHex,
  }) async {
    lastLogoTint = '#C2410C';
    return LogoUploadContractResponse(
      (b) => b
        ..assetId = 'logo-asset-1'
        ..uploadUrl = 'https://storage.example.com/logo'
        ..expiresInSeconds = 900
        ..brandTintHex = '#C2410C',
    );
  }
}

void main() {
  testWidgets('BrandMemoryScreen shows locked rule and preserves locked=true on save',
      (tester) async {
    final mem = _MemStore();
    final tokenStore = TokenStore(mem);
    final repo = _SeededOnboardingRepo();
    final ctrl = OnboardingController(
      repo: repo,
      tokenStore: tokenStore,
      draftStore: DraftStore(mem),
      uploadService: UploadService(
        assetsApi: AssetsApi(Dio(), standardSerializers),
        stateStore: mem,
      ),
    );
    await ctrl.loadAll();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          secureKvStoreProvider.overrideWithValue(mem),
          tokenStoreProvider.overrideWithValue(tokenStore),
          onboardingRepositoryProvider.overrideWithValue(repo),
          onboardingControllerProvider.overrideWith((_) => ctrl),
          authControllerProvider.overrideWith(
            (ref) => AuthController(
              tokenStore: tokenStore,
              authRepo: AuthRepository(dio: Dio(), tokenStore: tokenStore),
            ),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('en'),
          home: BrandMemoryScreen(),
        ),
      ),
    );
    await tester.pump();

    expect(find.textContaining('Hello, Ravi'), findsOneWidget);
    expect(find.text('Never blame customers'), findsOneWidget);
    expect(find.text('Locked rule'), findsOneWidget);
    expect(find.byIcon(Icons.lock_outline), findsOneWidget);

    await tester.tap(find.text('Friendly'));
    await tester.pump();
    await tester.ensureVisible(find.text('Save brand memory'));
    await tester.tap(find.text('Save brand memory'));
    await tester.pump();

    expect(repo.lastSavedMemory, isNotNull);
    final lockedRule =
        repo.lastSavedMemory!.firstWhere((i) => i.key == 'rule_never_blame_customers');
    expect(lockedRule.locked, isTrue);
  });

  testWidgets('BusinessSwitcherSheet shows each business with its own memory chips',
      (tester) async {
    final mem = _MemStore();
    final tokenStore = TokenStore(mem);
    final repo = _SeededOnboardingRepo();
    final ctrl = OnboardingController(
      repo: repo,
      tokenStore: tokenStore,
      draftStore: DraftStore(mem),
      uploadService: UploadService(
        assetsApi: AssetsApi(Dio(), standardSerializers),
        stateStore: mem,
      ),
    );
    await ctrl.loadAll();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          onboardingControllerProvider.overrideWith((_) => ctrl),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Scaffold(
            body: BusinessSwitcherSheet(
              onAddBusiness: () {},
              onEditBusiness: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Gajera Oil Mill'), findsOneWidget);
    expect(find.text('Kesar Grain Mart'), findsOneWidget);
    // Distinct memory chips per business
    expect(find.text('Warm'), findsOneWidget);
    expect(find.text('Clean bottom'), findsOneWidget);
    expect(find.text('Professional'), findsOneWidget);
    expect(find.text('Crisp card'), findsOneWidget);
    expect(find.text('Add business'), findsOneWidget);
    expect(find.text('Edit'), findsNWidgets(2));
    expect(find.text('Archive'), findsNWidgets(2));
  });

  testWidgets('LogoStepScreen uploads cropped logo and shows brand tint chip preview',
      (tester) async {
    final mem = _MemStore();
    final tokenStore = TokenStore(mem);
    final repo = _SeededOnboardingRepo();

    final apiDio = Dio(BaseOptions(baseUrl: 'https://api.example.com'))
      ..httpClientAdapter = _FnAdapter((opts) async {
        if (opts.path == '/v1/assets/uploads') {
          return ResponseBody.fromString(
            jsonEncode({
              'asset_id': 'logo-asset-1',
              'upload_id': 'up-logo',
              'storage_key': 'b1/logo-asset-1/original',
              'part_size_bytes': 1024,
              'expires_in_seconds': 900,
              'parts': [
                {'part_number': 1, 'url': 'https://storage.example.com/logo/1'},
              ],
            }),
            200,
            headers: {
              Headers.contentTypeHeader: ['application/json'],
            },
          );
        }
        return ResponseBody.fromString(
          jsonEncode({
            'asset_id': 'logo-asset-1',
            'status': 'uploading',
            'verification_queued': true,
          }),
          200,
          headers: {
            Headers.contentTypeHeader: ['application/json'],
          },
        );
      });
    final storageDio = Dio()
      ..httpClientAdapter = _FnAdapter((_) async {
        return ResponseBody.fromString('', 200, headers: {'etag': ['"etag-logo"']});
      });

    final uploadSvc = UploadService(
      assetsApi: AssetsApi(apiDio, standardSerializers),
      stateStore: mem,
      storageDio: storageDio,
    );
    final ctrl = OnboardingController(
      repo: repo,
      tokenStore: tokenStore,
      draftStore: DraftStore(mem),
      uploadService: uploadSvc,
    );
    await ctrl.loadAll();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          logoPickerServiceProvider.overrideWithValue(_FakeLogoPicker()),
          onboardingControllerProvider.overrideWith((_) => ctrl),
          authControllerProvider.overrideWith(
            (ref) => AuthController(
              tokenStore: tokenStore,
              authRepo: AuthRepository(dio: Dio(), tokenStore: tokenStore),
            ),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('en'),
          home: LogoStepScreen(),
        ),
      ),
    );
    await tester.pump();

    expect(find.textContaining('Hello, Ravi'), findsOneWidget);
    await tester.ensureVisible(find.text('Choose from gallery'));
    await tester.tap(find.text('Choose from gallery'));
    await tester.pumpAndSettle();

    expect(repo.lastLogoTint, '#C2410C');
    expect(find.textContaining('#C2410C'), findsOneWidget);
    uploadSvc.dispose();
  });
}
