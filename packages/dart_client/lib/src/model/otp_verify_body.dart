//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'otp_verify_body.g.dart';

/// OtpVerifyBody
///
/// Properties:
/// * [appVersion] 
/// * [code] 
/// * [device] 
/// * [deviceId] 
/// * [phoneE164] 
/// * [platform] 
@BuiltValue()
abstract class OtpVerifyBody implements Built<OtpVerifyBody, OtpVerifyBodyBuilder> {
  @BuiltValueField(wireName: r'app_version')
  String? get appVersion;

  @BuiltValueField(wireName: r'code')
  String get code;

  @BuiltValueField(wireName: r'device')
  String? get device;

  @BuiltValueField(wireName: r'device_id')
  String? get deviceId;

  @BuiltValueField(wireName: r'phone_e164')
  String get phoneE164;

  @BuiltValueField(wireName: r'platform')
  OtpVerifyBodyPlatformEnum? get platform;
  // enum platformEnum {  ios,  android,  web,  };

  OtpVerifyBody._();

  factory OtpVerifyBody([void updates(OtpVerifyBodyBuilder b)]) = _$OtpVerifyBody;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(OtpVerifyBodyBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<OtpVerifyBody> get serializer => _$OtpVerifyBodySerializer();
}

class _$OtpVerifyBodySerializer implements PrimitiveSerializer<OtpVerifyBody> {
  @override
  final Iterable<Type> types = const [OtpVerifyBody, _$OtpVerifyBody];

  @override
  final String wireName = r'OtpVerifyBody';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    OtpVerifyBody object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.appVersion != null) {
      yield r'app_version';
      yield serializers.serialize(
        object.appVersion,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'code';
    yield serializers.serialize(
      object.code,
      specifiedType: const FullType(String),
    );
    if (object.device != null) {
      yield r'device';
      yield serializers.serialize(
        object.device,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.deviceId != null) {
      yield r'device_id';
      yield serializers.serialize(
        object.deviceId,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'phone_e164';
    yield serializers.serialize(
      object.phoneE164,
      specifiedType: const FullType(String),
    );
    if (object.platform != null) {
      yield r'platform';
      yield serializers.serialize(
        object.platform,
        specifiedType: const FullType.nullable(OtpVerifyBodyPlatformEnum),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    OtpVerifyBody object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required OtpVerifyBodyBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'app_version':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.appVersion = valueDes;
          break;
        case r'code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.code = valueDes;
          break;
        case r'device':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.device = valueDes;
          break;
        case r'device_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.deviceId = valueDes;
          break;
        case r'phone_e164':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.phoneE164 = valueDes;
          break;
        case r'platform':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(OtpVerifyBodyPlatformEnum),
          ) as OtpVerifyBodyPlatformEnum?;
          if (valueDes == null) continue;
          result.platform = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  OtpVerifyBody deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = OtpVerifyBodyBuilder();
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


class OtpVerifyBodyPlatformEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'ios')
  static const OtpVerifyBodyPlatformEnum ios = _$otpVerifyBodyPlatformEnum_ios;
  @BuiltValueEnumConst(wireName: r'android')
  static const OtpVerifyBodyPlatformEnum android = _$otpVerifyBodyPlatformEnum_android;
  @BuiltValueEnumConst(wireName: r'web')
  static const OtpVerifyBodyPlatformEnum web = _$otpVerifyBodyPlatformEnum_web;

  static Serializer<OtpVerifyBodyPlatformEnum> get serializer => _$otpVerifyBodyPlatformEnumSerializer;

  const OtpVerifyBodyPlatformEnum._(String name): super(name);

  static BuiltSet<OtpVerifyBodyPlatformEnum> get values => _$otpVerifyBodyPlatformEnumValues;
  static OtpVerifyBodyPlatformEnum valueOf(String name) => _$otpVerifyBodyPlatformEnumValueOf(name);
}

