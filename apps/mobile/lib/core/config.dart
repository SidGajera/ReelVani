/// Build-time environment configuration via `--dart-define` (never hard-coded secrets or URLs).
abstract final class AppConfig {
  static const String flavor = String.fromEnvironment('APP_FLAVOR', defaultValue: 'dev');
  static const String apiBaseUrl = String.fromEnvironment('API_BASE_URL');
  static const String appVersion = String.fromEnvironment('APP_VERSION', defaultValue: '0.1.0');
  static const String sentryDsn = String.fromEnvironment('SENTRY_DSN');

  static bool get isConfigured => apiBaseUrl.isNotEmpty;
}
