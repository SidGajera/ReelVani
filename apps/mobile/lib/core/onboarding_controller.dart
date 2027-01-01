import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reelvani_api/reelvani_api.dart';
import 'auth_controller.dart';
import 'draft_store.dart';
import 'error_mapper.dart';
import 'logo_picker.dart';
import 'onboarding_repository.dart';
import 'token_store.dart';
import 'upload_service.dart';

class OnboardingState {
  const OnboardingState({
    this.isLoading = false,
    this.isSaving = false,
    this.isUploadingLogo = false,
    this.logoUploadProgress = 0.0,
    this.profile,
    this.businesses = const [],
    this.activeBusinessId,
    this.memoryByBusiness = const {},
    this.lastUploadedBrandTintHex,
    this.errorMessage,
  });

  final bool isLoading;
  final bool isSaving;
  final bool isUploadingLogo;
  final double logoUploadProgress;
  final ProfileResponse? profile;
  final List<BusinessResponse> businesses;
  final String? activeBusinessId;
  final Map<String, List<BrandMemoryItem>> memoryByBusiness;
  final String? lastUploadedBrandTintHex;
  final String? errorMessage;

  BusinessResponse? get activeBusiness {
    if (businesses.isEmpty) return null;
    if (activeBusinessId != null) {
      for (final b in businesses) {
        if (b.id == activeBusinessId) return b;
      }
    }
    return businesses.first;
  }

  List<BrandMemoryItem> memoryFor(String? businessId) {
    if (businessId == null || businessId.isEmpty) return const [];
    return memoryByBusiness[businessId] ?? const [];
  }

  List<BrandMemoryItem> get activeMemory => memoryFor(activeBusiness?.id);

  String get displayName {
    final fn = profile?.firstName?.trim();
    if (fn != null && fn.isNotEmpty) return fn;
    return 'friend';
  }

  OnboardingState copyWith({
    bool? isLoading,
    bool? isSaving,
    bool? isUploadingLogo,
    double? logoUploadProgress,
    ProfileResponse? profile,
    List<BusinessResponse>? businesses,
    String? activeBusinessId,
    Map<String, List<BrandMemoryItem>>? memoryByBusiness,
    String? lastUploadedBrandTintHex,
    String? errorMessage,
    bool clearError = false,
  }) {
    return OnboardingState(
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      isUploadingLogo: isUploadingLogo ?? this.isUploadingLogo,
      logoUploadProgress: logoUploadProgress ?? this.logoUploadProgress,
      profile: profile ?? this.profile,
      businesses: businesses ?? this.businesses,
      activeBusinessId: activeBusinessId ?? this.activeBusinessId,
      memoryByBusiness: memoryByBusiness ?? this.memoryByBusiness,
      lastUploadedBrandTintHex: lastUploadedBrandTintHex ?? this.lastUploadedBrandTintHex,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

final Provider<SecureKeyValueStore> secureKvStoreProvider =
    Provider<SecureKeyValueStore>((ref) => FlutterSecureKeyValueStore());

final Provider<DraftStore> draftStoreProvider =
    Provider<DraftStore>((ref) => DraftStore(ref.watch(secureKvStoreProvider)));

final Provider<AssetsApi> assetsApiProvider = Provider<AssetsApi>(
  (ref) => AssetsApi(ref.watch(apiClientProvider).dio, standardSerializers),
);

final Provider<UploadService> uploadServiceProvider = Provider<UploadService>((ref) {
  final svc = UploadService(
    assetsApi: ref.watch(assetsApiProvider),
    stateStore: ref.watch(secureKvStoreProvider),
  );
  ref.onDispose(svc.dispose);
  return svc;
});

final Provider<LogoPickerService> logoPickerServiceProvider =
    Provider<LogoPickerService>((ref) => const UnconfiguredLogoPickerService());

final Provider<OnboardingRepository> onboardingRepositoryProvider =
    Provider<OnboardingRepository>(
  (ref) => OnboardingRepository(dio: ref.watch(apiClientProvider).dio),
);

final StateNotifierProvider<OnboardingController, OnboardingState> onboardingControllerProvider =
    StateNotifierProvider<OnboardingController, OnboardingState>((ref) {
  return OnboardingController(
    repo: ref.watch(onboardingRepositoryProvider),
    tokenStore: ref.watch(tokenStoreProvider),
    draftStore: ref.watch(draftStoreProvider),
    uploadService: ref.watch(uploadServiceProvider),
    onProfileSaved: (firstName) {
      ref.read(authControllerProvider.notifier).handleProfileUpdated(firstName: firstName);
    },
  );
});

class OnboardingController extends StateNotifier<OnboardingState> {
  OnboardingController({
    required OnboardingRepository repo,
    required TokenStore tokenStore,
    required DraftStore draftStore,
    required UploadService uploadService,
    void Function(String firstName)? onProfileSaved,
  })  : _repo = repo,
        _tokenStore = tokenStore,
        _draftStore = draftStore,
        _uploadService = uploadService,
        _onProfileSaved = onProfileSaved,
        super(const OnboardingState());

  final OnboardingRepository _repo;
  final TokenStore _tokenStore;
  final DraftStore _draftStore;
  final UploadService _uploadService;
  final void Function(String firstName)? _onProfileSaved;

  static const List<String> categories = [
    'Farm fresh',
    'Home kitchen',
    'Flour mill',
    'Cold-pressed oil',
    'Wholesale grain',
  ];

  static const List<String> supportedLanguages = ['gu', 'hi', 'mr', 'en'];

  Future<void> loadAll() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final profile = await _repo.getProfile();
      final businesses = await _repo.listBusinesses();
      final savedActive = await _tokenStore.readActiveBusinessId();
      String? activeId;
      if (businesses.isNotEmpty) {
        final found = savedActive != null && businesses.any((b) => b.id == savedActive);
        activeId = found ? savedActive : businesses.first.id;
        await _tokenStore.saveActiveBusinessId(activeId);
      }

      final memMap = <String, List<BrandMemoryItem>>{};
      for (final b in businesses) {
        try {
          memMap[b.id] = await _repo.getBrandMemory(businessId: b.id);
        } catch (_) {
          memMap[b.id] = const [];
        }
      }

      state = state.copyWith(
        isLoading: false,
        profile: profile,
        businesses: businesses,
        activeBusinessId: activeId,
        memoryByBusiness: memMap,
      );
    } catch (e) {
      final mapped = mapDioError(e);
      state = state.copyWith(isLoading: false, errorMessage: mapped.message);
    }
  }

  Future<bool> saveProfile({
    required String firstName,
    String? lastName,
    String? email,
    required String language,
  }) async {
    state = state.copyWith(isSaving: true, clearError: true);
    try {
      final updated = await _repo.updateProfile(
        firstName: firstName,
        lastName: lastName,
        email: email,
        language: language,
      );
      await _draftStore.clearPersonalDraft();
      _onProfileSaved?.call(updated.firstName ?? firstName);
      state = state.copyWith(isSaving: false, profile: updated);
      return true;
    } catch (e) {
      final mapped = mapDioError(e);
      state = state.copyWith(isSaving: false, errorMessage: mapped.message);
      return false;
    }
  }

  Future<BusinessResponse?> saveBusiness({
    String? existingBusinessId,
    required String name,
    String? category,
    required String languageDefault,
    String? city,
    String? stateName,
    String? addressLine1,
    String? addressLine2,
    String? pincode,
    String? phone,
    String? description,
  }) async {
    state = state.copyWith(isSaving: true, clearError: true);
    final phoneE164 = _normalizeIndianPhone(phone);
    try {
      final BusinessResponse saved;
      if (existingBusinessId == null || existingBusinessId.isEmpty) {
        saved = await _repo.createBusiness(
          name: name,
          category: category,
          languageDefault: languageDefault,
          city: city,
          state: stateName,
          addressLine1: addressLine1,
          addressLine2: addressLine2,
          pincode: pincode,
          phoneE164: phoneE164,
          description: description,
        );
      } else {
        saved = await _repo.updateBusiness(
          businessId: existingBusinessId,
          name: name,
          category: category,
          languageDefault: languageDefault,
          city: city,
          state: stateName,
          addressLine1: addressLine1,
          addressLine2: addressLine2,
          pincode: pincode,
          phoneE164: phoneE164,
          description: description,
        );
      }
      await _draftStore.clearBusinessDraft(businessId: existingBusinessId);
      await _tokenStore.saveActiveBusinessId(saved.id);

      final updatedList = [...state.businesses];
      final idx = updatedList.indexWhere((b) => b.id == saved.id);
      if (idx >= 0) {
        updatedList[idx] = saved;
      } else {
        updatedList.add(saved);
      }

      List<BrandMemoryItem> mem = state.memoryByBusiness[saved.id] ?? const [];
      try {
        mem = await _repo.getBrandMemory(businessId: saved.id);
      } catch (_) {}

      final nextMemMap = Map<String, List<BrandMemoryItem>>.from(state.memoryByBusiness)
        ..[saved.id] = mem;

      state = state.copyWith(
        isSaving: false,
        businesses: updatedList,
        activeBusinessId: saved.id,
        memoryByBusiness: nextMemMap,
      );
      return saved;
    } catch (e) {
      final mapped = mapDioError(e);
      state = state.copyWith(isSaving: false, errorMessage: mapped.message);
      return null;
    }
  }

  Future<void> switchBusiness(String businessId) async {
    if (!state.businesses.any((b) => b.id == businessId)) return;
    await _tokenStore.saveActiveBusinessId(businessId);
    state = state.copyWith(activeBusinessId: businessId, clearError: true);
    if (!state.memoryByBusiness.containsKey(businessId)) {
      await loadBrandMemory(businessId);
    }
  }

  Future<bool> archiveBusiness(String businessId) async {
    state = state.copyWith(isSaving: true, clearError: true);
    try {
      await _repo.archiveBusiness(businessId);
      final remaining = state.businesses.where((b) => b.id != businessId).toList();
      final nextActive = remaining.isEmpty ? null : remaining.first.id;
      if (nextActive != null) {
        await _tokenStore.saveActiveBusinessId(nextActive);
      }
      final nextMem = Map<String, List<BrandMemoryItem>>.from(state.memoryByBusiness)
        ..remove(businessId);
      state = state.copyWith(
        isSaving: false,
        businesses: remaining,
        activeBusinessId: nextActive,
        memoryByBusiness: nextMem,
      );
      return true;
    } catch (e) {
      final mapped = mapDioError(e);
      state = state.copyWith(isSaving: false, errorMessage: mapped.message);
      return false;
    }
  }

  Future<void> loadBrandMemory(String businessId) async {
    try {
      final items = await _repo.getBrandMemory(businessId: businessId);
      final nextMap = Map<String, List<BrandMemoryItem>>.from(state.memoryByBusiness)
        ..[businessId] = items;
      state = state.copyWith(memoryByBusiness: nextMap);
    } catch (e) {
      final mapped = mapDioError(e);
      state = state.copyWith(errorMessage: mapped.message);
    }
  }

  Future<bool> saveBrandMemory({
    required String businessId,
    required String tone,
    required String captionStyle,
  }) async {
    state = state.copyWith(isSaving: true, clearError: true);
    try {
      final items = <BrandMemoryItem>[
        OnboardingRepository.makeMemoryItem(
          key: 'tone',
          value: {'value': tone},
        ),
        OnboardingRepository.makeMemoryItem(
          key: 'caption_style',
          value: {'preset': captionStyle},
        ),
        // Locked rule is always preserved and sent as locked=true.
        OnboardingRepository.makeMemoryItem(
          key: 'rule_never_blame_customers',
          value: {'text': 'Never blame customers'},
          locked: true,
        ),
      ];
      final saved = await _repo.putBrandMemory(businessId: businessId, items: items);
      final nextMap = Map<String, List<BrandMemoryItem>>.from(state.memoryByBusiness)
        ..[businessId] = saved;
      state = state.copyWith(isSaving: false, memoryByBusiness: nextMap);
      return true;
    } catch (e) {
      final mapped = mapDioError(e);
      state = state.copyWith(isSaving: false, errorMessage: mapped.message);
      return false;
    }
  }

  /// Uploads a square-cropped logo via the shared resumable UploadService, then registers
  /// the WCAG AA brand tint through POST /v1/businesses/{id}/logo.
  Future<String?> uploadLogo({
    required String businessId,
    required PickedLogo logo,
  }) async {
    state = state.copyWith(
      isUploadingLogo: true,
      logoUploadProgress: 0.0,
      clearError: true,
    );
    final sub = _uploadService.progressStream.listen((p) {
      if (p.uploadKey == 'logo_$businessId') {
        state = state.copyWith(logoUploadProgress: p.fraction);
      }
    });
    try {
      final result = await _uploadService.uploadBytes(
        uploadKey: 'logo_$businessId',
        bytes: logo.bytes,
        mime: logo.mime,
        kind: UploadCreateBodyKindEnum.logo,
        businessId: businessId,
      );
      final contract = await _repo.registerLogoContract(
        businessId: businessId,
        bytes: result.bytes,
        mime: logo.mime,
        sha256Hex: result.sha256Hex,
        dominantHex: logo.dominantHex,
      );
      final updatedList = state.businesses.map((b) {
        if (b.id != businessId) return b;
        return b.rebuild((bb) => bb
          ..logoAssetId = result.assetId
          ..brandTintHex = contract.brandTintHex);
      }).toList();

      state = state.copyWith(
        isUploadingLogo: false,
        logoUploadProgress: 1.0,
        businesses: updatedList,
        lastUploadedBrandTintHex: contract.brandTintHex,
      );
      return contract.brandTintHex;
    } catch (e) {
      final mapped = mapDioError(e);
      state = state.copyWith(
        isUploadingLogo: false,
        errorMessage: mapped.message,
      );
      return null;
    } finally {
      await sub.cancel();
    }
  }

  String? _normalizeIndianPhone(String? raw) {
    if (raw == null) return null;
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return null;
    if (digits.length == 10) return '+91$digits';
    if (digits.length == 12 && digits.startsWith('91')) return '+$digits';
    return '+$digits';
  }
}
