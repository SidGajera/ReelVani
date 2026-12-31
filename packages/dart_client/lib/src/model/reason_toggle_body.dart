//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'reason_toggle_body.g.dart';

/// ReasonToggleBody
///
/// Properties:
/// * [enabled] 
/// * [reason] 
@BuiltValue()
abstract class ReasonToggleBody implements Built<ReasonToggleBody, ReasonToggleBodyBuilder> {
  @BuiltValueField(wireName: r'enabled')
  bool get enabled;

  @BuiltValueField(wireName: r'reason')
  String? get reason;

  ReasonToggleBody._();

  factory ReasonToggleBody([void updates(ReasonToggleBodyBuilder b)]) = _$ReasonToggleBody;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ReasonToggleBodyBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ReasonToggleBody> get serializer => _$ReasonToggleBodySerializer();
}

class _$ReasonToggleBodySerializer implements PrimitiveSerializer<ReasonToggleBody> {
  @override
  final Iterable<Type> types = const [ReasonToggleBody, _$ReasonToggleBody];

  @override
  final String wireName = r'ReasonToggleBody';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ReasonToggleBody object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'enabled';
    yield serializers.serialize(
      object.enabled,
      specifiedType: const FullType(bool),
    );
    if (object.reason != null) {
      yield r'reason';
      yield serializers.serialize(
        object.reason,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ReasonToggleBody object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ReasonToggleBodyBuilder result,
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
        case r'reason':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.reason = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ReasonToggleBody deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ReasonToggleBodyBuilder();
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


