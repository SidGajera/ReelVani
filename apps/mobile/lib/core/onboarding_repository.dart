import 'package:built_collection/built_collection.dart';
import 'package:built_value/json_object.dart';
import 'package:dio/dio.dart';
import 'package:reelvani_api/reelvani_api.dart';

/// Repository wrapping the generated OpenAPI OnboardingApi.
/// Never hand-writes API models or DTOs.
class OnboardingRepository {
  OnboardingRepository({required Dio dio})
      : _api = OnboardingApi(dio, standardSerializers);

  final OnboardingApi _api;

  Future<ProfileResponse> getProfile() async {
    final res = await _api.getMyProfileV1MeProfileGet();
    final data = res.data;
    if (data == null) throw StateError('Empty profile response');
    return data;
  }

  Future<ProfileResponse> updateProfile({
    required String firstName,
    String? lastName,
    String? email,
    required String language,
  }) async {
    final langEnum = _profileLang(language);
    final body = ProfileUpdateBody(
      (b) => b
        ..firstName = firstName.trim()
        ..lastName = (lastName?.trim().isEmpty ?? true) ? '' : lastName!.trim()
        ..email = (email?.trim().isEmpty ?? true) ? null : email!.trim().toLowerCase()
        ..language = langEnum,
    );
    final res = await _api.putMyProfileV1MeProfilePut(profileUpdateBody: body);
    final data = res.data;
    if (data == null) throw StateError('Empty profile update response');
    return data;
  }

  Future<List<BusinessResponse>> listBusinesses() async {
    final res = await _api.getBusinessesV1BusinessesGet();
    return res.data?.items?.toList() ?? const [];
  }

  Future<BusinessResponse> createBusiness({
    required String name,
    String? category,
    required String languageDefault,
    String? city,
    String? state,
    String? addressLine1,
    String? addressLine2,
    String? pincode,
    String? phoneE164,
    String? description,
  }) async {
    final body = BusinessCreateBody(
      (b) => b
        ..name = name.trim()
        ..category = _nullIfEmpty(category)
        ..languageDefault = _createLang(languageDefault)
        ..city = _nullIfEmpty(city)
        ..state = _nullIfEmpty(state)
        ..addressLine1 = _nullIfEmpty(addressLine1)
        ..addressLine2 = _nullIfEmpty(addressLine2)
        ..pincode = _nullIfEmpty(pincode)
        ..phoneE164 = _nullIfEmpty(phoneE164)
        ..description = _nullIfEmpty(description),
    );
    final res = await _api.postBusinessV1BusinessesPost(businessCreateBody: body);
    final data = res.data;
    if (data == null) throw StateError('Empty create business response');
    return data;
  }

  Future<BusinessResponse> updateBusiness({
    required String businessId,
    String? name,
    String? category,
    String? languageDefault,
    String? city,
    String? state,
    String? addressLine1,
    String? addressLine2,
    String? pincode,
    String? phoneE164,
    String? description,
  }) async {
    final body = BusinessUpdateBody(
      (b) => b
        ..name = _nullIfEmpty(name)
        ..category = _nullIfEmpty(category)
        ..languageDefault = languageDefault == null ? null : _updateLang(languageDefault)
        ..city = _nullIfEmpty(city)
        ..state = _nullIfEmpty(state)
        ..addressLine1 = _nullIfEmpty(addressLine1)
        ..addressLine2 = _nullIfEmpty(addressLine2)
        ..pincode = _nullIfEmpty(pincode)
        ..phoneE164 = _nullIfEmpty(phoneE164)
        ..description = _nullIfEmpty(description),
    );
    final res = await _api.putBusinessV1BusinessesBusinessIdPut(
      businessId: businessId,
      businessUpdateBody: body,
    );
    final data = res.data;
    if (data == null) throw StateError('Empty update business response');
    return data;
  }

  Future<void> archiveBusiness(String businessId) async {
    await _api.deleteBusinessV1BusinessesBusinessIdDelete(businessId: businessId);
  }

  Future<LogoUploadContractResponse> registerLogoContract({
    required String businessId,
    required int bytes,
    required String mime,
    required String sha256Hex,
    String? dominantHex,
  }) async {
    final body = LogoUploadContractBody(
      (b) => b
        ..bytes = bytes
        ..mime = _logoMime(mime)
        ..sha256 = sha256Hex
        ..dominantHex = dominantHex,
    );
    final res = await _api.postBusinessLogoContractV1BusinessesBusinessIdLogoPost(
      businessId: businessId,
      logoUploadContractBody: body,
    );
    final data = res.data;
    if (data == null) throw StateError('Empty logo contract response');
    return data;
  }

  Future<List<BrandMemoryItem>> getBrandMemory({required String businessId}) async {
    final res = await _api.getBrandMemoryV1BrandMemoryGet(xBusinessId: businessId);
    return res.data?.items?.toList() ?? const [];
  }

  Future<List<BrandMemoryItem>> putBrandMemory({
    required String businessId,
    required List<BrandMemoryItem> items,
  }) async {
    final body = BrandMemoryPutBody(
      (b) => b..items = ListBuilder<BrandMemoryItem>(items),
    );
    final res = await _api.putBrandMemoryV1BrandMemoryPut(
      xBusinessId: businessId,
      brandMemoryPutBody: body,
    );
    return res.data?.items?.toList() ?? const [];
  }

  static BrandMemoryItem makeMemoryItem({
    required String key,
    required Map<String, Object?> value,
    bool locked = false,
  }) {
    final jsonMap = <String, JsonObject?>{
      for (final entry in value.entries)
        entry.key: entry.value == null ? null : JsonObject(entry.value!),
    };
    return BrandMemoryItem(
      (b) => b
        ..key = key
        ..locked = locked
        ..source_ = BrandMemoryItemSource_Enum.user
        ..valueJson = MapBuilder<String, JsonObject?>(jsonMap),
    );
  }

  String? _nullIfEmpty(String? v) {
    if (v == null) return null;
    final t = v.trim();
    return t.isEmpty ? null : t;
  }

  ProfileUpdateBodyLanguageEnum _profileLang(String code) {
    switch (code) {
      case 'hi':
        return ProfileUpdateBodyLanguageEnum.hi;
      case 'mr':
        return ProfileUpdateBodyLanguageEnum.mr;
      case 'en':
        return ProfileUpdateBodyLanguageEnum.en;
      default:
        return ProfileUpdateBodyLanguageEnum.gu;
    }
  }

  BusinessCreateBodyLanguageDefaultEnum _createLang(String code) {
    switch (code) {
      case 'hi':
        return BusinessCreateBodyLanguageDefaultEnum.hi;
      case 'mr':
        return BusinessCreateBodyLanguageDefaultEnum.mr;
      case 'en':
        return BusinessCreateBodyLanguageDefaultEnum.en;
      default:
        return BusinessCreateBodyLanguageDefaultEnum.gu;
    }
  }

  BusinessUpdateBodyLanguageDefaultEnum _updateLang(String code) {
    switch (code) {
      case 'hi':
        return BusinessUpdateBodyLanguageDefaultEnum.hi;
      case 'mr':
        return BusinessUpdateBodyLanguageDefaultEnum.mr;
      case 'en':
        return BusinessUpdateBodyLanguageDefaultEnum.en;
      default:
        return BusinessUpdateBodyLanguageDefaultEnum.gu;
    }
  }

  LogoUploadContractBodyMimeEnum _logoMime(String mime) {
    switch (mime.toLowerCase()) {
      case 'image/jpeg':
      case 'image/jpg':
        return LogoUploadContractBodyMimeEnum.imageSlashJpeg;
      case 'image/webp':
        return LogoUploadContractBodyMimeEnum.imageSlashWebp;
      default:
        return LogoUploadContractBodyMimeEnum.imageSlashPng;
    }
  }
}
