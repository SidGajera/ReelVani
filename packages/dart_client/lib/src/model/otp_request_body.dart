//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'otp_request_body.g.dart';

/// OtpRequestBody
///
/// Properties:
/// * [phoneE164] 
@BuiltValue()
abstract class OtpRequestBody implements Built<OtpRequestBody, OtpRequestBodyBuilder> {
  @BuiltValueField(wireName: r'phone_e164')
  String get phoneE164;

  OtpRequestBody._();

  factory OtpRequestBody([void updates(OtpRequestBodyBuilder b)]) = _$OtpRequestBody;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(OtpRequestBodyBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<OtpRequestBody> get serializer => _$OtpRequestBodySerializer();
}

class _$OtpRequestBodySerializer implements PrimitiveSerializer<OtpRequestBody> {
  @override
  final Iterable<Type> types = const [OtpRequestBody, _$OtpRequestBody];

  @override
  final String wireName = r'OtpRequestBody';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    OtpRequestBody object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'phone_e164';
    yield serializers.serialize(
      object.phoneE164,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    OtpRequestBody object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required OtpRequestBodyBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'phone_e164':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.phoneE164 = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  OtpRequestBody deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = OtpRequestBodyBuilder();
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


