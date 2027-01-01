import 'package:flutter/services.dart';

/// Android SMS User Consent API bridge (zero READ_SMS / RECEIVE_SMS permission).
/// Gracefully returns null on unsupported platforms or when native listener is absent.
abstract interface class SmsUserConsentService {
  Future<String?> listenForOneTimeCode();
  Future<void> stop();
}

class PlatformSmsUserConsentService implements SmsUserConsentService {
  static const _channel = MethodChannel('com.gajera.reelvani/sms_user_consent');

  @override
  Future<String?> listenForOneTimeCode() async {
    try {
      final raw = await _channel.invokeMethod<String>('startUserConsent');
      if (raw == null) return null;
      return extractSixDigitOtp(raw);
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _channel.invokeMethod<void>('stopUserConsent');
    } on PlatformException {
      // Ignore cleanup errors.
    } on MissingPluginException {
      // Ignore when native handler is absent.
    }
  }
}

/// Extract the first 6-digit OTP code from pasted text or SMS User Consent message.
String? extractSixDigitOtp(String text) {
  final match = RegExp(r'\b(\d{6})\b').firstMatch(text);
  return match?.group(1);
}
