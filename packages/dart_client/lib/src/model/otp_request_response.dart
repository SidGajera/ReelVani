//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'otp_request_response.g.dart';

/// OtpRequestResponse
///
/// Properties:
/// * [expiresInSeconds] 
/// * [resendAfterSeconds] 
/// * [status] 
@BuiltValue()
abstract class OtpRequestResponse implements Built<OtpRequestResponse, OtpRequestResponseBuilder> {
  @BuiltValueField(wireName: r'expires_in_seconds')
  int get expiresInSeconds;

  @BuiltValueField(wireName: r'resend_after_seconds')
  int get resendAfterSeconds;

  @BuiltValueField(wireName: r'status')
  OtpRequestResponseStatusEnum? get status;
  // enum statusEnum {  queued,  };

  OtpRequestResponse._();

  factory OtpRequestResponse([void updates(OtpRequestResponseBuilder b)]) = _$OtpRequestResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(OtpRequestResponseBuilder b) => b
      ..status = OtpRequestResponseStatusEnum.valueOf('queued');

  @BuiltValueSerializer(custom: true)
  static Serializer<OtpRequestResponse> get serializer => _$OtpRequestResponseSerializer();
}

class _$OtpRequestResponseSerializer implements PrimitiveSerializer<OtpRequestResponse> {
  @override
  final Iterable<Type> types = const [OtpRequestResponse, _$OtpRequestResponse];

  @override
  final String wireName = r'OtpRequestResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    OtpRequestResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'expires_in_seconds';
    yield serializers.serialize(
      object.expiresInSeconds,
      specifiedType: const FullType(int),
    );
    yield r'resend_after_seconds';
    yield serializers.serialize(
      object.resendAfterSeconds,
      specifiedType: const FullType(int),
    );
    if (object.status != null) {
      yield r'status';
      yield serializers.serialize(
        object.status,
        specifiedType: const FullType(OtpRequestResponseStatusEnum),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    OtpRequestResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required OtpRequestResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'expires_in_seconds':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.expiresInSeconds = valueDes;
          break;
        case r'resend_after_seconds':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.resendAfterSeconds = valueDes;
          break;
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(OtpRequestResponseStatusEnum),
          ) as OtpRequestResponseStatusEnum?;
          if (valueDes == null) continue;
          result.status = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  OtpRequestResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = OtpRequestResponseBuilder();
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


class OtpRequestResponseStatusEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'queued')
  static const OtpRequestResponseStatusEnum queued = _$otpRequestResponseStatusEnum_queued;

  static Serializer<OtpRequestResponseStatusEnum> get serializer => _$otpRequestResponseStatusEnumSerializer;

  const OtpRequestResponseStatusEnum._(String name): super(name);

  static BuiltSet<OtpRequestResponseStatusEnum> get values => _$otpRequestResponseStatusEnumValues;
  static OtpRequestResponseStatusEnum valueOf(String name) => _$otpRequestResponseStatusEnumValueOf(name);
}

