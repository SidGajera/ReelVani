//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

import 'dart:async';

import 'package:built_value/json_object.dart';
import 'package:built_value/serializer.dart';
import 'package:dio/dio.dart';

import 'package:reelvani_api/src/api_util.dart';
import 'package:reelvani_api/src/model/http_validation_error.dart';
import 'package:reelvani_api/src/model/policy_check_request_body.dart';
import 'package:reelvani_api/src/model/policy_check_response.dart';

class PolicyApi {

  final Dio _dio;

  final Serializers _serializers;

  const PolicyApi(this._dio, this._serializers);

  /// Get the latest saved Policy Shield check for a project
  /// 
  ///
  /// Parameters:
  /// * [projectId] 
  /// * [xBusinessId] 
  /// * [authorization] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [PolicyCheckResponse] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<PolicyCheckResponse>> getPolicyCheckV1ProjectsProjectIdPolicyCheckGet({ 
    required String projectId,
    String? xBusinessId,
    String? authorization,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/v1/projects/{project_id}/policy-check'.replaceAll('{' r'project_id' '}', encodePathParameter(_serializers, projectId, const FullType(String)),);
    final _options = Options(
      method: r'GET',
      headers: <String, dynamic>{
        r'X-Business-Id': xBusinessId,
        r'Authorization': authorization,
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[],
        ...?extra,
      },
      validateStatus: validateStatus,
    );

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    PolicyCheckResponse? _responseData;

    try {
      final rawResponse = _response.data;
      _responseData = rawResponse == null ? null : _serializers.deserialize(
        rawResponse,
        specifiedType: const FullType(PolicyCheckResponse),
      ) as PolicyCheckResponse;

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<PolicyCheckResponse>(
      data: _responseData,
      headers: _response.headers,
      isRedirect: _response.isRedirect,
      requestOptions: _response.requestOptions,
      redirects: _response.redirects,
      statusCode: _response.statusCode,
      statusMessage: _response.statusMessage,
      extra: _response.extra,
    );
  }

  /// Run Policy Shield (music licence, risky claims, blame copy, Face Lock) and save row
  /// 
  ///
  /// Parameters:
  /// * [projectId] 
  /// * [policyCheckRequestBody] 
  /// * [xBusinessId] 
  /// * [authorization] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [PolicyCheckResponse] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<PolicyCheckResponse>> postPolicyCheckV1ProjectsProjectIdPolicyCheckPost({ 
    required String projectId,
    required PolicyCheckRequestBody policyCheckRequestBody,
    String? xBusinessId,
    String? authorization,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/v1/projects/{project_id}/policy-check'.replaceAll('{' r'project_id' '}', encodePathParameter(_serializers, projectId, const FullType(String)),);
    final _options = Options(
      method: r'POST',
      headers: <String, dynamic>{
        r'X-Business-Id': xBusinessId,
        r'Authorization': authorization,
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[],
        ...?extra,
      },
      contentType: 'application/json',
      validateStatus: validateStatus,
    );

    dynamic _bodyData;

    try {
      const _type = FullType(PolicyCheckRequestBody);
      _bodyData = _serializers.serialize(policyCheckRequestBody, specifiedType: _type);

    } catch(error, stackTrace) {
      throw DioException(
         requestOptions: _options.compose(
          _dio.options,
          _path,
        ),
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    final _response = await _dio.request<Object>(
      _path,
      data: _bodyData,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    PolicyCheckResponse? _responseData;

    try {
      final rawResponse = _response.data;
      _responseData = rawResponse == null ? null : _serializers.deserialize(
        rawResponse,
        specifiedType: const FullType(PolicyCheckResponse),
      ) as PolicyCheckResponse;

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<PolicyCheckResponse>(
      data: _responseData,
      headers: _response.headers,
      isRedirect: _response.isRedirect,
      requestOptions: _response.requestOptions,
      redirects: _response.redirects,
      statusCode: _response.statusCode,
      statusMessage: _response.statusMessage,
      extra: _response.extra,
    );
  }

}
