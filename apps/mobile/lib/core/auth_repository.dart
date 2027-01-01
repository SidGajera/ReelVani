import 'package:dio/dio.dart';
import 'package:reelvani_api/reelvani_api.dart';
import 'config.dart';
import 'token_store.dart';

/// Auth repository strictly backed by the generated `reelvani_api` client.
/// Never logs tokens, OTP codes, or phone numbers.
class AuthRepository {
  AuthRepository({
    required Dio dio,
    required TokenStore tokenStore,
  })  : _tokenStore = tokenStore,
        _authApi = AuthApi(dio, standardSerializers),
        _mobileApi = MobileApi(dio, standardSerializers);

  final TokenStore _tokenStore;
  final AuthApi _authApi;
  final MobileApi _mobileApi;

  Future<OtpRequestResponse> requestOtp(String phoneE164) async {
    final body = OtpRequestBody((b) => b..phoneE164 = phoneE164);
    final res = await _authApi.otpRequestV1AuthOtpRequestPost(otpRequestBody: body);
    return res.data!;
  }

  Future<TokenPairResponse> verifyOtp({
    required String phoneE164,
    required String code,
  }) async {
    final deviceId = await _tokenStore.getOrCreateDeviceId();
    final body = OtpVerifyBody((b) => b
      ..phoneE164 = phoneE164
      ..code = code
      ..deviceId = deviceId
      ..platform = OtpVerifyBodyPlatformEnum.android
      ..appVersion = AppConfig.appVersion);
    final res = await _authApi.otpVerifyV1AuthOtpVerifyPost(otpVerifyBody: body);
    final pair = res.data!;
    await _tokenStore.saveTokens(
      accessToken: pair.accessToken,
      refreshToken: pair.refreshToken,
    );
    return pair;
  }

  Future<({String accessToken, String refreshToken})?> refresh(String refreshToken) async {
    final deviceId = await _tokenStore.getOrCreateDeviceId();
    final body = RefreshBody((b) => b
      ..refreshToken = refreshToken
      ..deviceId = deviceId
      ..platform = RefreshBodyPlatformEnum.android
      ..appVersion = AppConfig.appVersion);
    final res = await _authApi.authRefreshV1AuthRefreshPost(refreshBody: body);
    final pair = res.data;
    if (pair == null) return null;
    return (accessToken: pair.accessToken, refreshToken: pair.refreshToken);
  }

  Future<MeResponse> fetchMe() async {
    final res = await _authApi.getMeV1MeGet();
    return res.data!;
  }

  Future<void> logout() async {
    final refreshToken = await _tokenStore.readRefreshToken();
    try {
      if (refreshToken != null && refreshToken.isNotEmpty) {
        final body = LogoutBody((b) => b..refreshToken = refreshToken);
        await _authApi.authLogoutV1AuthLogoutPost(logoutBody: body);
      }
    } finally {
      await _tokenStore.clearTokens();
    }
  }

  Future<void> logoutAllDevices() async {
    try {
      await _mobileApi.logoutAllSessionsV1AuthLogoutAllPost();
    } finally {
      await _tokenStore.clearTokens();
    }
  }
}
