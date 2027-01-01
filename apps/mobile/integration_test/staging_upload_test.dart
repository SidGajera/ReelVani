import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:reelvani_api/reelvani_api.dart';
import 'package:reelvani_mobile/core/api_client.dart';
import 'package:reelvani_mobile/core/token_store.dart';
import 'package:reelvani_mobile/core/upload_service.dart';

class _MemStore implements SecureKeyValueStore {
  final Map<String, String> data = {};
  @override
  Future<void> delete(String key) async => data.remove(key);
  @override
  Future<String?> read(String key) async => data[key];
  @override
  Future<void> write(String key, String value) async => data[key] = value;
}

/// Opt-in integration test that uploads a real 5 s MP4 clip to the staging server.
/// Never hard-codes URLs or tokens. Run with:
/// flutter test integration_test/staging_upload_test.dart \
///   --dart-define=RUN_STAGING_UPLOAD_TEST=true \
///   --dart-define=STAGING_API_URL=https://staging.example.com \
///   --dart-define=STAGING_ACCESS_TOKEN=... \
///   --dart-define=STAGING_BUSINESS_ID=... \
///   --dart-define=STAGING_CLIP_PATH=/path/to/clip_5s.mp4
void main() {
  const enabled = bool.fromEnvironment('RUN_STAGING_UPLOAD_TEST', defaultValue: false);
  const apiUrl = String.fromEnvironment('STAGING_API_URL');
  const accessToken = String.fromEnvironment('STAGING_ACCESS_TOKEN');
  const businessId = String.fromEnvironment('STAGING_BUSINESS_ID');
  const clipPath = String.fromEnvironment('STAGING_CLIP_PATH');

  test(
    'uploads a 5s clip to staging server and polls until ready',
    () async {
      final clipFile = File(clipPath);
      expect(await clipFile.exists(), isTrue, reason: 'STAGING_CLIP_PATH must exist');
      final bytes = Uint8List.fromList(await clipFile.readAsBytes());

      final mem = _MemStore();
      final tokenStore = TokenStore(mem);
      await tokenStore.saveTokens(accessToken: accessToken, refreshToken: 'unused');
      await tokenStore.saveActiveBusinessId(businessId);

      final client = ApiClient(
        baseUrl: apiUrl,
        appVersion: '0.1.0',
        localeCode: 'en',
        tokenStore: tokenStore,
      );
      final assetsApi = AssetsApi(client.dio, standardSerializers);
      final uploadSvc = UploadService(assetsApi: assetsApi, stateStore: mem);

      final result = await uploadSvc.uploadBytes(
        uploadKey: 'staging_5s_test',
        bytes: bytes,
        mime: 'video/mp4',
        kind: UploadCreateBodyKindEnum.sourceVideo,
        businessId: businessId,
        durationMs: 5000,
      );
      expect(result.assetId, isNotEmpty);

      // Poll GET /v1/assets until ready or rejected (3 s backoff, max 20 tries).
      AssetListItemStatusEnum? finalStatus;
      for (var i = 0; i < 20; i++) {
        final res = await assetsApi.getAssetsV1AssetsGet(
          kind: 'source_video',
          limit: 50,
          xBusinessId: businessId,
        );
        final match = res.data?.items?.where((a) => a.id == result.assetId).firstOrNull;
        if (match != null &&
            (match.status == AssetListItemStatusEnum.ready ||
                match.status == AssetListItemStatusEnum.rejected)) {
          finalStatus = match.status;
          break;
        }
        await Future<void>.delayed(const Duration(seconds: 3));
      }

      expect(finalStatus, AssetListItemStatusEnum.ready);
      uploadSvc.dispose();
    },
    skip: (!enabled || apiUrl.isEmpty || accessToken.isEmpty || businessId.isEmpty || clipPath.isEmpty)
        ? 'Skipped without RUN_STAGING_UPLOAD_TEST=true and STAGING_* dart-defines.'
        : null,
  );
}
