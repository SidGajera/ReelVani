//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'refresh_body.g.dart';

/// RefreshBody
///
/// Properties:
/// * [appVersion] 
/// * [device] 
/// * [deviceId] 
/// * [platform] 
/// * [refreshToken] 
@BuiltValue()
abstract class RefreshBody implements Built<RefreshBody, RefreshBodyBuilder> {
  @BuiltValueField(wireName: r'app_version')
  String? get appVersion;

  @BuiltValueField(wireName: r'device')
  String? get device;

  @BuiltValueField(wireName: r'device_id')
  String? get deviceId;

  @BuiltValueField(wireName: r'platform')
  RefreshBodyPlatformEnum? get platform;
  // enum platformEnum {  ios,  android,  web,  };

  @BuiltValueField(wireName: r'refresh_token')
  String get refreshToken;

  RefreshBody._();

  factory RefreshBody([void updates(RefreshBodyBuilder b)]) = _$RefreshBody;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(RefreshBodyBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<RefreshBody> get serializer => _$RefreshBodySerializer();
}

class _$RefreshBodySerializer implements PrimitiveSerializer<RefreshBody> {
  @override
  final Iterable<Type> types = const [RefreshBody, _$RefreshBody];

  @override
  final String wireName = r'RefreshBody';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    RefreshBody object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.appVersion != null) {
      yield r'app_version';
      yield serializers.serialize(
        object.appVersion,
        specifiedType: const FullType.nullable(String),
      );
    }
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
    if (object.platform != null) {
      yield r'platform';
      yield serializers.serialize(
        object.platform,
        specifiedType: const FullType.nullable(RefreshBodyPlatformEnum),
      );
    }
    yield r'refresh_token';
    yield serializers.serialize(
      object.refreshToken,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    RefreshBody object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required RefreshBodyBuilder result,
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
        case r'platform':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(RefreshBodyPlatformEnum),
          ) as RefreshBodyPlatformEnum?;
          if (valueDes == null) continue;
          result.platform = valueDes;
          break;
        case r'refresh_token':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.refreshToken = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  RefreshBody deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = RefreshBodyBuilder();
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


class RefreshBodyPlatformEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'ios')
  static const RefreshBodyPlatformEnum ios = _$refreshBodyPlatformEnum_ios;
  @BuiltValueEnumConst(wireName: r'android')
  static const RefreshBodyPlatformEnum android = _$refreshBodyPlatformEnum_android;
  @BuiltValueEnumConst(wireName: r'web')
  static const RefreshBodyPlatformEnum web = _$refreshBodyPlatformEnum_web;

  static Serializer<RefreshBodyPlatformEnum> get serializer => _$refreshBodyPlatformEnumSerializer;

  const RefreshBodyPlatformEnum._(String name): super(name);

  static BuiltSet<RefreshBodyPlatformEnum> get values => _$refreshBodyPlatformEnumValues;
  static RefreshBodyPlatformEnum valueOf(String name) => _$refreshBodyPlatformEnumValueOf(name);
}

