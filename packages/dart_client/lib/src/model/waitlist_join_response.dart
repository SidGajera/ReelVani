//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'waitlist_join_response.g.dart';

/// WaitlistJoinResponse
///
/// Properties:
/// * [deduplicated] 
/// * [message] 
/// * [status] 
@BuiltValue()
abstract class WaitlistJoinResponse implements Built<WaitlistJoinResponse, WaitlistJoinResponseBuilder> {
  @BuiltValueField(wireName: r'deduplicated')
  bool get deduplicated;

  @BuiltValueField(wireName: r'message')
  String get message;

  @BuiltValueField(wireName: r'status')
  WaitlistJoinResponseStatusEnum get status;
  // enum statusEnum {  joined,  already_joined,  };

  WaitlistJoinResponse._();

  factory WaitlistJoinResponse([void updates(WaitlistJoinResponseBuilder b)]) = _$WaitlistJoinResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(WaitlistJoinResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<WaitlistJoinResponse> get serializer => _$WaitlistJoinResponseSerializer();
}

class _$WaitlistJoinResponseSerializer implements PrimitiveSerializer<WaitlistJoinResponse> {
  @override
  final Iterable<Type> types = const [WaitlistJoinResponse, _$WaitlistJoinResponse];

  @override
  final String wireName = r'WaitlistJoinResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    WaitlistJoinResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'deduplicated';
    yield serializers.serialize(
      object.deduplicated,
      specifiedType: const FullType(bool),
    );
    yield r'message';
    yield serializers.serialize(
      object.message,
      specifiedType: const FullType(String),
    );
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(WaitlistJoinResponseStatusEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    WaitlistJoinResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required WaitlistJoinResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'deduplicated':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.deduplicated = valueDes;
          break;
        case r'message':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.message = valueDes;
          break;
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(WaitlistJoinResponseStatusEnum),
          ) as WaitlistJoinResponseStatusEnum;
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
  WaitlistJoinResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = WaitlistJoinResponseBuilder();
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


class WaitlistJoinResponseStatusEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'joined')
  static const WaitlistJoinResponseStatusEnum joined = _$waitlistJoinResponseStatusEnum_joined;
  @BuiltValueEnumConst(wireName: r'already_joined')
  static const WaitlistJoinResponseStatusEnum alreadyJoined = _$waitlistJoinResponseStatusEnum_alreadyJoined;

  static Serializer<WaitlistJoinResponseStatusEnum> get serializer => _$waitlistJoinResponseStatusEnumSerializer;

  const WaitlistJoinResponseStatusEnum._(String name): super(name);

  static BuiltSet<WaitlistJoinResponseStatusEnum> get values => _$waitlistJoinResponseStatusEnumValues;
  static WaitlistJoinResponseStatusEnum valueOf(String name) => _$waitlistJoinResponseStatusEnumValueOf(name);
}

