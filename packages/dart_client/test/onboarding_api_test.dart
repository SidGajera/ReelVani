import 'package:test/test.dart';
import 'package:reelvani_api/reelvani_api.dart';


/// tests for OnboardingApi
void main() {
  final instance = ReelvaniApi().getOnboardingApi();

  group(OnboardingApi, () {
    // Archive (soft-delete) a business
    //
    //Future deleteBusinessV1BusinessesBusinessIdDelete(String businessId, { String authorization }) async
    test('test deleteBusinessV1BusinessesBusinessIdDelete', () async {
      // TODO
    });

    // Get brand memory for the active business (X-Business-Id)
    //
    //Future<BrandMemoryListResponse> getBrandMemoryV1BrandMemoryGet({ String xBusinessId, String authorization }) async
    test('test getBrandMemoryV1BrandMemoryGet', () async {
      // TODO
    });

    // List accessible businesses (ETag supported)
    //
    //Future<BusinessListResponse> getBusinessesV1BusinessesGet({ String authorization }) async
    test('test getBusinessesV1BusinessesGet', () async {
      // TODO
    });

    // Get personal profile
    //
    //Future<ProfileResponse> getMyProfileV1MeProfileGet({ String authorization }) async
    test('test getMyProfileV1MeProfileGet', () async {
      // TODO
    });

    // Queue a full portable ZIP export for one business (7-day signed download URL)
    //
    //Future<BusinessExportResponse> postBusinessExportV1BusinessesBusinessIdExportPost(String businessId, { String authorization }) async
    test('test postBusinessExportV1BusinessesBusinessIdExportPost', () async {
      // TODO
    });

    // Create presigned logo upload URL and save WCAG AA brand tint
    //
    //Future<LogoUploadContractResponse> postBusinessLogoContractV1BusinessesBusinessIdLogoPost(String businessId, LogoUploadContractBody logoUploadContractBody, { String authorization }) async
    test('test postBusinessLogoContractV1BusinessesBusinessIdLogoPost', () async {
      // TODO
    });

    // Create a business and seed category default brand memory
    //
    //Future<BusinessResponse> postBusinessV1BusinessesPost(BusinessCreateBody businessCreateBody, { String authorization }) async
    test('test postBusinessV1BusinessesPost', () async {
      // TODO
    });

    // Upsert brand memory entries for the active business (X-Business-Id)
    //
    //Future<BrandMemoryListResponse> putBrandMemoryV1BrandMemoryPut(BrandMemoryPutBody brandMemoryPutBody, { String xBusinessId, String authorization }) async
    test('test putBrandMemoryV1BrandMemoryPut', () async {
      // TODO
    });

    // Update business details
    //
    //Future<BusinessResponse> putBusinessV1BusinessesBusinessIdPut(String businessId, BusinessUpdateBody businessUpdateBody, { String authorization }) async
    test('test putBusinessV1BusinessesBusinessIdPut', () async {
      // TODO
    });

    // Update personal profile
    //
    //Future<ProfileResponse> putMyProfileV1MeProfilePut(ProfileUpdateBody profileUpdateBody, { String authorization }) async
    test('test putMyProfileV1MeProfilePut', () async {
      // TODO
    });

  });
}
