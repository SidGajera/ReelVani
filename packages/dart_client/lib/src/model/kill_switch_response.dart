//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'kill_switch_response.g.dart';

/// KillSwitchResponse
///
/// Properties:
/// * [dbEnabled] 
/// * [effectiveEnabled] 
/// * [envEnabled] 
@BuiltValue()
abstract class KillSwitchResponse implements Built<KillSwitchResponse, KillSwitchResponseBuilder> {
  @BuiltValueField(wireName: r'db_enabled')
  bool get dbEnabled;

  @BuiltValueField(wireName: r'effective_enabled')
  bool get effectiveEnabled;

  @BuiltValueField(wireName: r'env_enabled')
  bool get envEnabled;

  KillSwitchResponse._();

  factory KillSwitchResponse([void updates(KillSwitchResponseBuilder b)]) = _$KillSwitchResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(KillSwitchResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<KillSwitchResponse> get serializer => _$KillSwitchResponseSerializer();
}

class _$KillSwitchResponseSerializer implements PrimitiveSerializer<KillSwitchResponse> {
  @override
  final Iterable<Type> types = const [KillSwitchResponse, _$KillSwitchResponse];

  @override
  final String wireName = r'KillSwitchResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    KillSwitchResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'db_enabled';
    yield serializers.serialize(
      object.dbEnabled,
      specifiedType: const FullType(bool),
    );
    yield r'effective_enabled';
    yield serializers.serialize(
      object.effectiveEnabled,
      specifiedType: const FullType(bool),
    );
    yield r'env_enabled';
    yield serializers.serialize(
      object.envEnabled,
      specifiedType: const FullType(bool),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    KillSwitchResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required KillSwitchResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'db_enabled':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.dbEnabled = valueDes;
          break;
        case r'effective_enabled':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.effectiveEnabled = valueDes;
          break;
        case r'env_enabled':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.envEnabled = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  KillSwitchResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = KillSwitchResponseBuilder();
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


