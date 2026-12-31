//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'reason_only_body.g.dart';

/// ReasonOnlyBody
///
/// Properties:
/// * [reason] 
@BuiltValue()
abstract class ReasonOnlyBody implements Built<ReasonOnlyBody, ReasonOnlyBodyBuilder> {
  @BuiltValueField(wireName: r'reason')
  String get reason;

  ReasonOnlyBody._();

  factory ReasonOnlyBody([void updates(ReasonOnlyBodyBuilder b)]) = _$ReasonOnlyBody;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ReasonOnlyBodyBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ReasonOnlyBody> get serializer => _$ReasonOnlyBodySerializer();
}

class _$ReasonOnlyBodySerializer implements PrimitiveSerializer<ReasonOnlyBody> {
  @override
  final Iterable<Type> types = const [ReasonOnlyBody, _$ReasonOnlyBody];

  @override
  final String wireName = r'ReasonOnlyBody';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ReasonOnlyBody object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'reason';
    yield serializers.serialize(
      object.reason,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ReasonOnlyBody object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ReasonOnlyBodyBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'reason':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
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
  ReasonOnlyBody deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ReasonOnlyBodyBuilder();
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


