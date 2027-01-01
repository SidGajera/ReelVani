import 'package:flutter/foundation.dart';
import 'config.dart';
import 'telemetry.dart';

/// Fixed allowlist of analytics event names (never add ad-hoc free-form event strings).
enum AnalyticsEvent {
  signInSuccess('sign_in_success'),
  uploadStart('upload_start'),
  uploadDone('upload_done'),
  editToolApplied('edit_tool_applied'),
  generateStart('generate_start'),
  generateDone('generate_done'),
  download('download'),
  share('share'),
  ticketCreated('ticket_created'),
  updatePromptShown('update_prompt_shown'),
  updateTapped('update_tapped'),
  updateFailed('update_failed');

  const AnalyticsEvent(this.wireName);
  final String wireName;
}

/// PII keys that MUST NEVER leave the device in analytics or crash payloads.
const Set<String> kForbiddenTelemetryKeys = {
  'phone',
  'phone_e164',
  'mobile',
  'name',
  'first_name',
  'last_name',
  'email',
  'business_name',
  'file_name',
  'filename',
  'token',
  'access_token',
  'refresh_token',
  'otp',
};

/// Removes PII keys and scrubs any phone/token substrings from string values.
Map<String, Object> sanitizeEventParameters(Map<String, Object?> raw) {
  final clean = <String, Object>{};
  for (final entry in raw.entries) {
    final k = entry.key.trim().toLowerCase();
    if (kForbiddenTelemetryKeys.contains(k)) continue;
    final v = entry.value;
    if (v == null) continue;
    if (v is String) {
      clean[entry.key] = redactPiiFromText(v);
    } else if (v is num || v is bool) {
      clean[entry.key] = v;
    }
  }
  return clean;
}

/// Pluggable analytics backend (swap in FirebaseAnalytics adapter once google-services.json is configured).
abstract interface class AnalyticsBackend {
  Future<void> setCollectionEnabled(bool enabled);
  Future<void> setUserId(String? hashedUserId);
  Future<void> logEvent(String name, Map<String, Object> parameters);
}

/// Pluggable crash reporting backend (swap in FirebaseCrashlytics adapter once google-services.json is configured).
abstract interface class CrashBackend {
  Future<void> setCollectionEnabled(bool enabled);
  Future<void> setUserId(String? hashedUserId);
  Future<void> setCustomKey(String key, String value);
  Future<void> recordError(
    Object error,
    StackTrace? stack, {
    bool fatal = false,
    String? reason,
  });
  void triggerTestCrash();
}

class NoopAnalyticsBackend implements AnalyticsBackend {
  const NoopAnalyticsBackend();

  @override
  Future<void> setCollectionEnabled(bool enabled) async {}

  @override
  Future<void> setUserId(String? hashedUserId) async {}

  @override
  Future<void> logEvent(String name, Map<String, Object> parameters) async {}
}

class NoopCrashBackend implements CrashBackend {
  const NoopCrashBackend();

  @override
  Future<void> setCollectionEnabled(bool enabled) async {}

  @override
  Future<void> setUserId(String? hashedUserId) async {}

  @override
  Future<void> setCustomKey(String key, String value) async {}

  @override
  Future<void> recordError(
    Object error,
    StackTrace? stack, {
    bool fatal = false,
    String? reason,
  }) async {}

  @override
  void triggerTestCrash() {
    throw StateError('Debug crash test triggered from ReelVani debug menu.');
  }
}

/// Central analytics + crash reporting facade obeying consent toggles and debug suppression.
class AnalyticsService {
  AnalyticsService({
    AnalyticsBackend? analyticsBackend,
    CrashBackend? crashBackend,
    bool? isDebugBuild,
    String? appVersion,
    String? flavor,
  })  : _analytics = analyticsBackend ?? const NoopAnalyticsBackend(),
        _crash = crashBackend ?? const NoopCrashBackend(),
        _isDebugBuild = isDebugBuild ?? kDebugMode,
        _appVersion = appVersion ?? AppConfig.appVersion,
        _flavor = flavor ?? AppConfig.flavor;

  final AnalyticsBackend _analytics;
  final CrashBackend _crash;
  final bool _isDebugBuild;
  final String _appVersion;
  final String _flavor;

  bool _analyticsConsent = false;
  bool _crashConsent = false;
  String? _hashedUserId;

  bool get effectiveAnalyticsEnabled => !_isDebugBuild && _analyticsConsent;
  bool get effectiveCrashEnabled => !_isDebugBuild && _crashConsent;
  String? get currentHashedUserId => _hashedUserId;

  Future<void> initKeys() async {
    await _crash.setCustomKey('app_version', _appVersion);
    await _crash.setCustomKey('flavor', _flavor);
    await _analytics.setCollectionEnabled(effectiveAnalyticsEnabled);
    await _crash.setCollectionEnabled(effectiveCrashEnabled);
  }

  Future<void> setAnalyticsCollectionEnabled(bool enabled) async {
    _analyticsConsent = enabled;
    await _analytics.setCollectionEnabled(effectiveAnalyticsEnabled);
  }

  Future<void> setCrashlyticsCollectionEnabled(bool enabled) async {
    _crashConsent = enabled;
    await _crash.setCollectionEnabled(effectiveCrashEnabled);
  }

  Future<void> setUserId(String? rawUserId) async {
    final hashed = (rawUserId == null || rawUserId.trim().isEmpty)
        ? null
        : hashUserIdForTelemetry(rawUserId.trim());
    _hashedUserId = hashed;
    await _analytics.setUserId(hashed);
    await _crash.setUserId(hashed);
  }

  Future<void> logEvent(
    AnalyticsEvent event, {
    Map<String, Object?> parameters = const {},
  }) async {
    if (!effectiveAnalyticsEnabled) return;
    final clean = sanitizeEventParameters(parameters);
    await _analytics.logEvent(event.wireName, clean);
  }

  Future<void> recordFlutterError(FlutterErrorDetails details) async {
    if (!effectiveCrashEnabled) return;
    await _crash.recordError(
      details.exception,
      details.stack,
      fatal: true,
      reason: redactPiiFromText(details.summary.toString()),
    );
  }

  Future<void> recordPlatformError(Object error, StackTrace stack) async {
    if (!effectiveCrashEnabled) return;
    await _crash.recordError(error, stack, fatal: true, reason: 'platform_error');
  }

  /// Logs API 5xx failures as non-fatal errors tagged with the request id (never phone/token).
  Future<void> recordApi5xxNonFatal({
    required int statusCode,
    required String path,
    required String requestId,
  }) async {
    if (statusCode < 500 || !effectiveCrashEnabled) return;
    await _crash.recordError(
      StateError('api_5xx status=$statusCode path=$path request_id=$requestId'),
      StackTrace.current,
      fatal: false,
      reason: 'api_5xx:$requestId',
    );
  }

  void triggerDebugTestCrash() {
    if (!_isDebugBuild) return;
    _crash.triggerTestCrash();
  }
}
