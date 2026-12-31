import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';
import 'config.dart';
import 'error_mapper.dart';

typedef ForceUpdateCallback = void Function(String? updateUrl, String? message);

const _kAccessTokenKey = 'rv_access_token';
const _kActiveBusinessIdKey = 'rv_active_business_id';

/// Generates an idempotency key for mutating POST endpoints (/projects, /generate, /tickets, etc.).
String newIdempotencyKey() => const Uuid().v4();

/// Shared Dio API client enforcing headers, GET-only backoff retries, error mapping, and 426 gate.
/// Never logs tokens, OTP codes, or phone numbers.
class ApiClient {
  ApiClient({
    required String baseUrl,
    required this.appVersion,
    required this.localeCode,
    FlutterSecureStorage? secureStorage,
    HttpClientAdapter? httpClientAdapter,
    this.onForceUpdate,
    this.maxGetRetries = 2,
  })  : _storage = secureStorage ?? const FlutterSecureStorage(),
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
          final token = await _storage.read(key: _kAccessTokenKey);
          final businessId = await _storage.read(key: _kActiveBusinessIdKey);
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          if (businessId != null && businessId.isNotEmpty) {
            options.headers['X-Business-Id'] = businessId;
          }
          options.headers['X-App-Version'] = appVersion;
          options.headers['Accept-Language'] = localeCode;
          options.headers['X-Request-ID'] = 'mob-${const Uuid().v4()}';
          handler.next(options);
        },
        onError: (err, handler) async {
          if (err.response?.statusCode == 426) {
            String? msg;
            String? url;
            final data = err.response?.data;
            if (data is Map<String, dynamic>) {
              msg = data['message'] as String?;
              url = data['update_url'] as String?;
            }
            onForceUpdate?.call(url, msg);
            handler.next(err);
            return;
          }

          // Retry with exponential backoff ONLY for idempotent GET requests.
          final req = err.requestOptions;
          final isGet = req.method.toUpperCase() == 'GET';
          final attempt = (req.extra['retry_attempt'] as int?) ?? 0;
          final status = err.response?.statusCode;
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
  final FlutterSecureStorage _storage;
  final ForceUpdateCallback? onForceUpdate;
  final int maxGetRetries;

  static ApiClient fromConfig({
    required String localeCode,
    ForceUpdateCallback? onForceUpdate,
  }) {
    return ApiClient(
      baseUrl: AppConfig.apiBaseUrl,
      appVersion: AppConfig.appVersion,
      localeCode: localeCode,
      onForceUpdate: onForceUpdate,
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
