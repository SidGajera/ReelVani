import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

final RegExp _bearerRe = RegExp(r'Bearer\s+[A-Za-z0-9\-._~+/]+=*', caseSensitive: false);
final RegExp _jwtRe = RegExp(r'\beyJ[A-Za-z0-9_-]{8,}\.[A-Za-z0-9_-]{8,}\.[A-Za-z0-9_-]{8,}\b');
final RegExp _phoneRe = RegExp(r'(?:\+91[\s\-]?)?[6-9]\d{9}\b');
final RegExp _otpRe = RegExp(r'((?:otp|code)[=:\s]+)\d{6}\b', caseSensitive: false);
final RegExp _tokenParamRe =
    RegExp(r'((?:access_token|refresh_token|authorization)[=:\s]+)[^\s,&"}]+', caseSensitive: false);

/// Returns a stable, non-reversible SHA-256 prefix for Sentry user scoping.
/// Never sends raw user IDs, phone numbers, or emails.
String hashUserIdForTelemetry(String rawUserId) {
  final digest = sha256.convert(utf8.encode('reelvani_telemetry_v1:$rawUserId')).toString();
  return digest.substring(0, 16);
}

/// Strips phone numbers, Bearer/JWT tokens, and OTP codes from telemetry text.
String redactPiiFromText(String input) {
  return input
      .replaceAll(_bearerRe, 'Bearer [REDACTED]')
      .replaceAll(_jwtRe, '[JWT_REDACTED]')
      .replaceAll(_otpRe, r'$1[OTP_REDACTED]')
      .replaceAll(_tokenParamRe, r'$1[TOKEN_REDACTED]')
      .replaceAll(_phoneRe, '[PHONE_REDACTED]');
}

SentryEvent? sanitizeTelemetryEvent(SentryEvent event, Hint hint) {
  final msg = event.message?.formatted;
  if (msg != null && msg.isNotEmpty) {
    event.message = SentryMessage(redactPiiFromText(msg));
  }
  final req = event.request;
  if (req != null && req.headers.isNotEmpty) {
    final cleanedHeaders = <String, String>{};
    for (final entry in req.headers.entries) {
      final k = entry.key.toLowerCase();
      if (k == 'authorization' || k == 'cookie' || k == 'set-cookie' || k == 'x-api-key') {
        cleanedHeaders[entry.key] = '[REDACTED]';
      } else {
        cleanedHeaders[entry.key] = redactPiiFromText(entry.value);
      }
    }
    req.headers = cleanedHeaders;
  }
  final exceptions = event.exceptions;
  if (exceptions != null) {
    for (final ex in exceptions) {
      if (ex.value != null && ex.value!.isNotEmpty) {
        ex.value = redactPiiFromText(ex.value!);
      }
    }
  }
  return event;
}

Breadcrumb? sanitizeBreadcrumb(Breadcrumb? breadcrumb, Hint hint) {
  if (breadcrumb == null) return null;
  final msg = breadcrumb.message;
  if (msg != null && msg.isNotEmpty) {
    breadcrumb.message = redactPiiFromText(msg);
  }
  return breadcrumb;
}

/// Sets hashed Sentry user id (never raw UUID, phone, or email).
Future<void> setTelemetryUserId(String? rawUserId) async {
  if (rawUserId == null || rawUserId.trim().isEmpty) {
    await Sentry.configureScope((scope) => scope.setUser(null));
    return;
  }
  await Sentry.configureScope(
    (scope) => scope.setUser(SentryUser(id: hashUserIdForTelemetry(rawUserId.trim()))),
  );
}

Future<void> recordStartupTiming(Duration elapsed) async {
  await Sentry.addBreadcrumb(
    Breadcrumb(
      category: 'startup',
      level: SentryLevel.info,
      message: 'cold_start_ms=${elapsed.inMilliseconds}',
    ),
  );
}
