import 'dart:async';
import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';
import 'config.dart';
import 'error_mapper.dart';
import 'token_store.dart';

typedef ForceUpdateCallback = void Function(String? updateUrl, String? message);
typedef SessionExpiredCallback = void Function();
typedef Api5xxCallback = void Function(int statusCode, String path, String requestId);
typedef RefreshTokensFn = Future<({String accessToken, String refreshToken})?> Function(
  String refreshToken,
);

/// Generates an idempotency key for mutating POST endpoints.
String newIdempotencyKey() => const Uuid().v4();

/// Shared Dio API client enforcing headers, single-flight 401 refresh lock (never loops),
/// GET-only exponential backoff retries, error mapping, and 426 ForceUpdate gate.
/// Never logs tokens, OTP codes, or phone numbers.
class ApiClient {
  ApiClient({
    required String baseUrl,
    required this.appVersion,
    required this.localeCode,
    TokenStore? tokenStore,
    HttpClientAdapter? httpClientAdapter,
    this.onForceUpdate,
    this.onSessionExpired,
    this.onApi5xx,
    this.refreshTokensFn,
    this.maxGetRetries = 2,
  })  : _tokenStore = tokenStore ?? TokenStore(),
        dio = Dio(
          BaseOptions(
            baseUrl: baseUrl,
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 20),
            sendTimeout: const Duration(seconds: 20),
          ),
        ) {
    if (httpClientAdapter != null) {
      dio.httpClientAdapter = httpClientAdapter;
    }
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final isRefresh = options.path.contains('/auth/refresh');
          if (!isRefresh && !options.headers.containsKey('Authorization')) {
            final token = await _tokenStore.readAccessToken();
            if (token != null && token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          }
          final businessId = await _tokenStore.readActiveBusinessId();
          if (businessId != null && businessId.isNotEmpty) {
            options.headers['X-Business-Id'] = businessId;
          }
          options.headers['X-App-Version'] = appVersion;
          options.headers['Accept-Language'] = localeCode;
          options.headers['X-Request-ID'] = 'mob-${const Uuid().v4()}';
          handler.next(options);
        },
        onError: (err, handler) async {
          final status = err.response?.statusCode;
          final data = err.response?.data;
          final errorCode = data is Map<String, dynamic> ? data['code'] as String? : null;

          if (status == 426) {
            final msg = data is Map<String, dynamic> ? data['message'] as String? : null;
            final url = data is Map<String, dynamic> ? data['update_url'] as String? : null;
            onForceUpdate?.call(url, msg);
            handler.next(err);
            return;
          }

          final req = err.requestOptions;
          if (status != null && status >= 500) {
            final rid = err.response?.headers.value('x-request-id') ??
                (req.headers['X-Request-ID']?.toString() ?? '-');
            onApi5xx?.call(status, req.path, rid);
          }
          final isAuthEndpoint = req.path.contains('/auth/refresh') ||
              req.path.contains('/auth/otp/');
          final alreadyRetried = req.extra['auth_retried'] == true;

          // Handle 401 with single-flight refresh lock; NEVER loop.
          if (status == 401 && !isAuthEndpoint) {
            if (errorCode == 'session_revoked' || alreadyRetried || refreshTokensFn == null) {
              await _tokenStore.clearTokens();
              onSessionExpired?.call();
              handler.next(err);
              return;
            }

            final newAccessToken = await _singleFlightRefresh();
            if (newAccessToken == null || newAccessToken.isEmpty) {
              await _tokenStore.clearTokens();
              onSessionExpired?.call();
              handler.next(err);
              return;
            }

            req.extra['auth_retried'] = true;
            req.headers['Authorization'] = 'Bearer $newAccessToken';
            try {
              final replayed = await dio.fetch<dynamic>(req);
              handler.resolve(replayed);
              return;
            } on DioException catch (replayErr) {
              if (replayErr.response?.statusCode == 401) {
                await _tokenStore.clearTokens();
                onSessionExpired?.call();
              }
              handler.next(replayErr);
              return;
            }
          }

          // Retry with exponential backoff ONLY for idempotent GET requests (non-401/426).
          final isGet = req.method.toUpperCase() == 'GET';
          final attempt = (req.extra['retry_attempt'] as int?) ?? 0;
          final retryableStatus = status == null || status >= 500 || status == 429;
          if (isGet && retryableStatus && attempt < maxGetRetries) {
            final delayMs = 200 * (1 << attempt);
            await Future<void>.delayed(Duration(milliseconds: delayMs));
            req.extra['retry_attempt'] = attempt + 1;
            try {
              final retried = await dio.fetch<dynamic>(req);
              handler.resolve(retried);
              return;
            } on DioException catch (retryErr) {
              handler.next(retryErr);
              return;
            }
          }
          handler.next(err);
        },
      ),
    );
  }

  final Dio dio;
  final String appVersion;
  final String localeCode;
  final TokenStore _tokenStore;
  final ForceUpdateCallback? onForceUpdate;
  final SessionExpiredCallback? onSessionExpired;
  final Api5xxCallback? onApi5xx;
  final RefreshTokensFn? refreshTokensFn;
  final int maxGetRetries;

  Completer<String?>? _refreshCompleter;

  Future<String?> _singleFlightRefresh() async {
    final inFlight = _refreshCompleter;
    if (inFlight != null) {
      return inFlight.future;
    }
    final completer = Completer<String?>();
    _refreshCompleter = completer;
    try {
      final refreshToken = await _tokenStore.readRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty || refreshTokensFn == null) {
        completer.complete(null);
        return null;
      }
      final pair = await refreshTokensFn!(refreshToken);
      if (pair == null) {
        completer.complete(null);
        return null;
      }
      await _tokenStore.saveTokens(
        accessToken: pair.accessToken,
        refreshToken: pair.refreshToken,
      );
      completer.complete(pair.accessToken);
      return pair.accessToken;
    } catch (_) {
      completer.complete(null);
      return null;
    } finally {
      _refreshCompleter = null;
    }
  }

  static ApiClient fromConfig({
    required String localeCode,
    TokenStore? tokenStore,
    ForceUpdateCallback? onForceUpdate,
    SessionExpiredCallback? onSessionExpired,
    Api5xxCallback? onApi5xx,
    RefreshTokensFn? refreshTokensFn,
  }) {
    return ApiClient(
      baseUrl: AppConfig.apiBaseUrl,
      appVersion: AppConfig.appVersion,
      localeCode: localeCode,
      tokenStore: tokenStore,
      onForceUpdate: onForceUpdate,
      onSessionExpired: onSessionExpired,
      onApi5xx: onApi5xx,
      refreshTokensFn: refreshTokensFn,
    );
  }

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await dio.get<T>(path, queryParameters: queryParameters);
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<Response<T>> post<T>(
    String path, {
    Object? data,
    String? idempotencyKey,
  }) async {
    try {
      return await dio.post<T>(
        path,
        data: data,
        options: idempotencyKey != null
            ? Options(headers: {'Idempotency-Key': idempotencyKey})
            : null,
      );
    } catch (e) {
      throw mapDioError(e);
    }
  }
}
