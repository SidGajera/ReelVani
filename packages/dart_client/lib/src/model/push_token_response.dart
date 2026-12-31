//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'push_token_response.g.dart';

/// PushTokenResponse
///
/// Properties:
/// * [id] 
/// * [lastSeenAt] 
/// * [platform] 
/// * [sessionId] 
@BuiltValue()
abstract class PushTokenResponse implements Built<PushTokenResponse, PushTokenResponseBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'last_seen_at')
  DateTime get lastSeenAt;

  @BuiltValueField(wireName: r'platform')
  PushTokenResponsePlatformEnum get platform;
  // enum platformEnum {  ios,  android,  web,  };

  @BuiltValueField(wireName: r'session_id')
  String? get sessionId;

  PushTokenResponse._();

  factory PushTokenResponse([void updates(PushTokenResponseBuilder b)]) = _$PushTokenResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PushTokenResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PushTokenResponse> get serializer => _$PushTokenResponseSerializer();
}

class _$PushTokenResponseSerializer implements PrimitiveSerializer<PushTokenResponse> {
  @override
  final Iterable<Type> types = const [PushTokenResponse, _$PushTokenResponse];

  @override
  final String wireName = r'PushTokenResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PushTokenResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'last_seen_at';
    yield serializers.serialize(
      object.lastSeenAt,
      specifiedType: const FullType(DateTime),
    );
    yield r'platform';
    yield serializers.serialize(
      object.platform,
      specifiedType: const FullType(PushTokenResponsePlatformEnum),
    );
    if (object.sessionId != null) {
      yield r'session_id';
      yield serializers.serialize(
        object.sessionId,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    PushTokenResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PushTokenResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'last_seen_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.lastSeenAt = valueDes;
          break;
        case r'platform':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(PushTokenResponsePlatformEnum),
          ) as PushTokenResponsePlatformEnum;
          result.platform = valueDes;
          break;
        case r'session_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.sessionId = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  PushTokenResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PushTokenResponseBuilder();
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


class PushTokenResponsePlatformEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'ios')
  static const PushTokenResponsePlatformEnum ios = _$pushTokenResponsePlatformEnum_ios;
  @BuiltValueEnumConst(wireName: r'android')
  static const PushTokenResponsePlatformEnum android = _$pushTokenResponsePlatformEnum_android;
  @BuiltValueEnumConst(wireName: r'web')
  static const PushTokenResponsePlatformEnum web = _$pushTokenResponsePlatformEnum_web;

  static Serializer<PushTokenResponsePlatformEnum> get serializer => _$pushTokenResponsePlatformEnumSerializer;

  const PushTokenResponsePlatformEnum._(String name): super(name);

  static BuiltSet<PushTokenResponsePlatformEnum> get values => _$pushTokenResponsePlatformEnumValues;
  static PushTokenResponsePlatformEnum valueOf(String name) => _$pushTokenResponsePlatformEnumValueOf(name);
}

