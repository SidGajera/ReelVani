import 'package:dio/dio.dart';

enum AppErrorKind {
  updateRequired,
  sessionRevoked,
  unauthorized,
  rateLimited,
  offline,
  generic,
}

class MappedApiError implements Exception {
  const MappedApiError({
    required this.kind,
    this.code,
    this.statusCode,
    this.requestId,
    this.message,
  });

  final AppErrorKind kind;
  final String? code;
  final int? statusCode;
  final String? requestId;
  final String? message;
}

MappedApiError mapDioError(Object error) {
  if (error is! DioException) {
    return const MappedApiError(kind: AppErrorKind.generic);
  }
  if (error.type == DioExceptionType.connectionError ||
      error.type == DioExceptionType.connectionTimeout ||
      error.type == DioExceptionType.receiveTimeout ||
      error.type == DioExceptionType.sendTimeout) {
    return const MappedApiError(kind: AppErrorKind.offline);
  }

  final status = error.response?.statusCode;
  String? code;
  String? requestId;
  String? message;
  final data = error.response?.data;
  if (data is Map<String, dynamic>) {
    code = data['code'] as String?;
    requestId = data['request_id'] as String?;
    message = data['message'] as String?;
  }

  if (status == 426 || code == 'app_update_required') {
    return MappedApiError(
      kind: AppErrorKind.updateRequired,
      code: code ?? 'app_update_required',
      statusCode: 426,
      requestId: requestId,
      message: message,
    );
  }
  if (status == 401 && code == 'session_revoked') {
    return MappedApiError(
      kind: AppErrorKind.sessionRevoked,
      code: code,
      statusCode: status,
      requestId: requestId,
      message: message,
    );
  }
  if (status == 401) {
    return MappedApiError(
      kind: AppErrorKind.unauthorized,
      code: code,
      statusCode: status,
      requestId: requestId,
      message: message,
    );
  }
  if (status == 429 || code == 'rate_limited') {
    return MappedApiError(
      kind: AppErrorKind.rateLimited,
      code: code,
      statusCode: status,
      requestId: requestId,
      message: message,
    );
  }
  return MappedApiError(
    kind: AppErrorKind.generic,
    code: code,
    statusCode: status,
    requestId: requestId,
    message: message,
  );
}
