import 'package:test/test.dart';
import 'package:reelvani_api/reelvani_api.dart';


/// tests for AssetsApi
void main() {
  final instance = ReelvaniApi().getAssetsApi();

  group(AssetsApi, () {
    // Soft-delete an asset
    //
    //Future deleteAssetV1AssetsAssetIdDelete(String assetId, { String xBusinessId, String authorization }) async
    test('test deleteAssetV1AssetsAssetIdDelete', () async {
      // TODO
    });

    // Get signed GET URL (expires in 15 minutes maximum, optional Content-Disposition)
    //
    //Future<SignedAssetUrlResponse> getAssetUrlV1AssetsAssetIdUrlGet(String assetId, { bool download, String xBusinessId, String authorization }) async
    test('test getAssetUrlV1AssetsAssetIdUrlGet', () async {
      // TODO
    });

    // List active business assets (returns 320 thumbnail variant only, ETag supported)
    //
    //Future<AssetListResponse> getAssetsV1AssetsGet({ String kind, int limit, String xBusinessId, String authorization }) async
    test('test getAssetsV1AssetsGet', () async {
      // TODO
    });

    // Create a 7-day signed share link redirecting to a <=15-min storage URL
    //
    //Future<ShareLinkResponse> postAssetShareLinkV1AssetsAssetIdShareLinkPost(String assetId, { String xBusinessId, String authorization }) async
    test('test postAssetShareLinkV1AssetsAssetIdShareLinkPost', () async {
      // TODO
    });

    // Complete multipart upload and enqueue worker verification/proxy/variants
    //
    //Future<UploadCompleteResponse> postAssetUploadCompleteV1AssetsUploadsAssetIdCompletePost(String assetId, UploadCompleteBody uploadCompleteBody, { String xBusinessId, String authorization }) async
    test('test postAssetUploadCompleteV1AssetsUploadsAssetIdCompletePost', () async {
      // TODO
    });

    // Create multipart upload and return presigned part URLs
    //
    //Future<UploadCreateResponse> postAssetUploadV1AssetsUploadsPost(UploadCreateBody uploadCreateBody, { String xBusinessId, String authorization }) async
    test('test postAssetUploadV1AssetsUploadsPost', () async {
      // TODO
    });

  });
}
