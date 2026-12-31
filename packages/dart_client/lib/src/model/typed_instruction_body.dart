//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'typed_instruction_body.g.dart';

/// TypedInstructionBody
///
/// Properties:
/// * [instruction] 
@BuiltValue()
abstract class TypedInstructionBody implements Built<TypedInstructionBody, TypedInstructionBodyBuilder> {
  @BuiltValueField(wireName: r'instruction')
  String get instruction;

  TypedInstructionBody._();

  factory TypedInstructionBody([void updates(TypedInstructionBodyBuilder b)]) = _$TypedInstructionBody;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(TypedInstructionBodyBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<TypedInstructionBody> get serializer => _$TypedInstructionBodySerializer();
}

class _$TypedInstructionBodySerializer implements PrimitiveSerializer<TypedInstructionBody> {
  @override
  final Iterable<Type> types = const [TypedInstructionBody, _$TypedInstructionBody];

  @override
  final String wireName = r'TypedInstructionBody';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    TypedInstructionBody object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'instruction';
    yield serializers.serialize(
      object.instruction,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    TypedInstructionBody object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required TypedInstructionBodyBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'instruction':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.instruction = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  TypedInstructionBody deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = TypedInstructionBodyBuilder();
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


