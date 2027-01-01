import 'package:reelvani_api/reelvani_api.dart';

/// Prepared FCM push token registration service.
/// Intentionally NOT triggered in F1: notification permission is requested in F5.
class PushRegistrationService {
  PushRegistrationService(this._mobileApi);

  final MobileApi _mobileApi;

  Future<void> registerTokenForSession({
    required String fcmToken,
    PushTokenBodyPlatformEnum platform = PushTokenBodyPlatformEnum.android,
  }) async {
    if (fcmToken.trim().isEmpty) return;
    final body = PushTokenBody((b) => b
      ..platform = platform
      ..token = fcmToken.trim());
    await _mobileApi.registerPushTokenV1MePushTokensPost(pushTokenBody: body);
  }

  Future<void> unregisterTokenForSession(String fcmToken) async {
    if (fcmToken.trim().isEmpty) return;
    final body = DeletePushTokenBody((b) => b..token = fcmToken.trim());
    await _mobileApi.deletePushTokenV1MePushTokensDelete(deletePushTokenBody: body);
  }
}
