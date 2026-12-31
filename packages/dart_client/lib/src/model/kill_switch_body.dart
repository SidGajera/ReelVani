//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'kill_switch_body.g.dart';

/// KillSwitchBody
///
/// Properties:
/// * [enabled] 
@BuiltValue()
abstract class KillSwitchBody implements Built<KillSwitchBody, KillSwitchBodyBuilder> {
  @BuiltValueField(wireName: r'enabled')
  bool get enabled;

  KillSwitchBody._();

  factory KillSwitchBody([void updates(KillSwitchBodyBuilder b)]) = _$KillSwitchBody;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(KillSwitchBodyBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<KillSwitchBody> get serializer => _$KillSwitchBodySerializer();
}

class _$KillSwitchBodySerializer implements PrimitiveSerializer<KillSwitchBody> {
  @override
  final Iterable<Type> types = const [KillSwitchBody, _$KillSwitchBody];

  @override
  final String wireName = r'KillSwitchBody';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    KillSwitchBody object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'enabled';
    yield serializers.serialize(
      object.enabled,
      specifiedType: const FullType(bool),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    KillSwitchBody object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required KillSwitchBodyBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'enabled':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.enabled = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  KillSwitchBody deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = KillSwitchBodyBuilder();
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


