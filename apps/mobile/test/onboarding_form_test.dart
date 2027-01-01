import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reelvani_api/reelvani_api.dart';
import 'package:reelvani_mobile/core/auth_controller.dart';
import 'package:reelvani_mobile/core/auth_repository.dart';
import 'package:reelvani_mobile/core/draft_store.dart';
import 'package:reelvani_mobile/core/onboarding_controller.dart';
import 'package:reelvani_mobile/core/onboarding_repository.dart';
import 'package:reelvani_mobile/core/token_store.dart';
import 'package:reelvani_mobile/core/upload_service.dart';
import 'package:reelvani_mobile/features/onboarding/profile_and_business_screen.dart';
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

class _FakeOnboardingRepo extends OnboardingRepository {
  _FakeOnboardingRepo() : super(dio: Dio());

  @override
  Future<ProfileResponse> getProfile() async => ProfileResponse(
        (b) => b
          ..id = 'u1'
          ..phoneE164 = '+919876543210'
          ..language = ProfileResponseLanguageEnum.gu
          ..phoneVerified = true,
      );

  @override
  Future<List<BusinessResponse>> listBusinesses() async => const [];

  @override
  Future<List<BrandMemoryItem>> getBrandMemory({required String businessId}) async => const [];
}

class _FakeAuthRepo extends AuthRepository {
  _FakeAuthRepo(TokenStore store) : super(dio: Dio(), tokenStore: store);
}

Widget _wrap({
  required _MemStore mem,
  required OnboardingRepository repo,
}) {
  final tokenStore = TokenStore(mem);
  final draftStore = DraftStore(mem);
  final uploadSvc = UploadService(
    assetsApi: AssetsApi(Dio(), standardSerializers),
    stateStore: mem,
  );
  return ProviderScope(
    overrides: [
      secureKvStoreProvider.overrideWithValue(mem),
      tokenStoreProvider.overrideWithValue(tokenStore),
      draftStoreProvider.overrideWithValue(draftStore),
      uploadServiceProvider.overrideWithValue(uploadSvc),
      onboardingRepositoryProvider.overrideWithValue(repo),
      authRepositoryProvider.overrideWithValue(_FakeAuthRepo(tokenStore)),
      authControllerProvider.overrideWith(
        (ref) => AuthController(
          tokenStore: tokenStore,
          authRepo: _FakeAuthRepo(tokenStore),
        ),
      ),
    ],
    child: const MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: Locale('en'),
      home: ProfileAndBusinessScreen(),
    ),
  );
}

void main() {
  testWidgets('Inline validation catches invalid email, empty names, bad pincode, and >500 desc',
      (tester) async {
    final mem = _MemStore();
    await tester.pumpWidget(_wrap(mem: mem, repo: _FakeOnboardingRepo()));
    await tester.pump(const Duration(milliseconds: 200));

    // Tap Save personal details with empty first name and bad email.
    await tester.enterText(find.byKey(const Key('field_email')), 'not-an-email');
    await tester.ensureVisible(find.byKey(const Key('btn_save_personal')));
    await tester.tap(find.byKey(const Key('btn_save_personal')));
    await tester.pump();

    expect(find.text('This field is required.'), findsOneWidget);
    expect(find.text('Enter a valid email address.'), findsOneWidget);

    // Fill invalid pincode and 505-character description.
    await tester.ensureVisible(find.byKey(const Key('field_pincode')));
    await tester.enterText(find.byKey(const Key('field_pincode')), '123');
    final longDesc = 'a' * 505;
    await tester.ensureVisible(find.byKey(const Key('field_description')));
    await tester.enterText(find.byKey(const Key('field_description')), longDesc);
    await tester.pump();

    expect(find.text('505/500'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('btn_save_business')));
    await tester.tap(find.byKey(const Key('btn_save_business')));
    await tester.pump();

    expect(find.text('Enter a valid 6-digit pincode.'), findsOneWidget);
    expect(find.text('Keep the description within 500 characters.'), findsOneWidget);
  });

  testWidgets('Drafts save locally and restore after simulated app kill/rebuild',
      (tester) async {
    final mem = _MemStore();

    // First session: user types personal & business info without saving.
    await tester.pumpWidget(_wrap(mem: mem, repo: _FakeOnboardingRepo()));
    await tester.pump(const Duration(milliseconds: 200));

    await tester.enterText(find.byKey(const Key('field_first_name')), 'Siddharth');
    await tester.enterText(find.byKey(const Key('field_business_name')), 'Gajera Oil Mill');
    await tester.pump();

    // Simulate app kill by unmounting and rebuilding a brand new widget tree with same store.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();

    await tester.pumpWidget(_wrap(mem: mem, repo: _FakeOnboardingRepo()));
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Draft restored from your last session.'), findsOneWidget);
    expect(find.text('Siddharth'), findsWidgets);
    expect(find.text('Gajera Oil Mill'), findsOneWidget);
    // Greets user by restored name!
    expect(find.textContaining('Hello, Siddharth'), findsOneWidget);
  });
}
