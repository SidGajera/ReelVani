import 'package:test/test.dart';
import 'package:reelvani_api/reelvani_api.dart';


/// tests for AuthApi
void main() {
  final instance = ReelvaniApi().getAuthApi();

  group(AuthApi, () {
    // Revoke refresh token and record logout audit event
    //
    //Future<LogoutResponse> authLogoutV1AuthLogoutPost(LogoutBody logoutBody) async
    test('test authLogoutV1AuthLogoutPost', () async {
      // TODO
    });

    // Rotate refresh token and issue a new 15-minute access JWT
    //
    //Future<TokenPairResponse> authRefreshV1AuthRefreshPost(RefreshBody refreshBody) async
    test('test authRefreshV1AuthRefreshPost', () async {
      // TODO
    });

    // Get signed-in user profile and accessible businesses (supports ETag / If-None-Match)
    //
    //Future<MeResponse> getMeV1MeGet({ String authorization }) async
    test('test getMeV1MeGet', () async {
      // TODO
    });

    // Request a 6-digit phone OTP (queued via transactional outbox)
    //
    //Future<OtpRequestResponse> otpRequestV1AuthOtpRequestPost(OtpRequestBody otpRequestBody) async
    test('test otpRequestV1AuthOtpRequestPost', () async {
      // TODO
    });

    // Verify a 6-digit phone OTP and issue access + refresh tokens
    //
    //Future<TokenPairResponse> otpVerifyV1AuthOtpVerifyPost(OtpVerifyBody otpVerifyBody) async
    test('test otpVerifyV1AuthOtpVerifyPost', () async {
      // TODO
    });

  });
}
