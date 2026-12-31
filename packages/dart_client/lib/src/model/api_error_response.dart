//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:reelvani_api/src/model/error_code.dart';
import 'package:reelvani_api/src/model/field_error.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'api_error_response.g.dart';

/// ApiErrorResponse
///
/// Properties:
/// * [code] 
/// * [fieldErrors] 
/// * [message] 
/// * [requestId] 
@BuiltValue()
abstract class ApiErrorResponse implements Built<ApiErrorResponse, ApiErrorResponseBuilder> {
  @BuiltValueField(wireName: r'code')
  ErrorCode get code;
  // enum codeEnum {  validation_error,  internal_error,  rate_limited,  not_authenticated,  token_expired,  token_invalid,  session_revoked,  account_inactive,  app_update_required,  business_header_required,  business_not_found,  project_not_found,  asset_not_found,  job_not_found,  session_not_found,  idempotency_key_conflict,  quota_exceeded,  policy_shield_blocked,  billing_disabled,  invalid_plan,  payment_provider_unavailable,  invalid_webhook_signature,  invalid_webhook_payload,  missing_event_id,  invalid_otp,  otp_expired,  otp_locked,  otp_cooldown,  edl_version_conflict,  invalid_job_transition,  no_failed_outputs,  share_link_invalid,  http_404,  http_405,  };

  @BuiltValueField(wireName: r'field_errors')
  BuiltList<FieldError>? get fieldErrors;

  @BuiltValueField(wireName: r'message')
  String get message;

  @BuiltValueField(wireName: r'request_id')
  String get requestId;

  ApiErrorResponse._();

  factory ApiErrorResponse([void updates(ApiErrorResponseBuilder b)]) = _$ApiErrorResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ApiErrorResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ApiErrorResponse> get serializer => _$ApiErrorResponseSerializer();
}

class _$ApiErrorResponseSerializer implements PrimitiveSerializer<ApiErrorResponse> {
  @override
  final Iterable<Type> types = const [ApiErrorResponse, _$ApiErrorResponse];

  @override
  final String wireName = r'ApiErrorResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ApiErrorResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'code';
    yield serializers.serialize(
      object.code,
      specifiedType: const FullType(ErrorCode),
    );
    if (object.fieldErrors != null) {
      yield r'field_errors';
      yield serializers.serialize(
        object.fieldErrors,
        specifiedType: const FullType.nullable(BuiltList, [FullType(FieldError)]),
      );
    }
    yield r'message';
    yield serializers.serialize(
      object.message,
      specifiedType: const FullType(String),
    );
    yield r'request_id';
    yield serializers.serialize(
      object.requestId,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ApiErrorResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ApiErrorResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ErrorCode),
          ) as ErrorCode;
          result.code = valueDes;
          break;
        case r'field_errors':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(FieldError)]),
          ) as BuiltList<FieldError>?;
          if (valueDes == null) continue;
          result.fieldErrors.replace(valueDes);
          break;
        case r'message':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.message = valueDes;
          break;
        case r'request_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.requestId = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ApiErrorResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ApiErrorResponseBuilder();
    final serializedList = (serialized as Iterable<Object?>).toList();
    final unhandled = <Object?>[];
    _deserializeProperties(
      serializers,
      serialized,
      specifiedType: specifiedType,
      serializedList: serializedList,
      unhandled: unhandled,
      result: result,
    );
    return result.build();
  }
}


