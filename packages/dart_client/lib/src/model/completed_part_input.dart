//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'completed_part_input.g.dart';

/// CompletedPartInput
///
/// Properties:
/// * [etag] 
/// * [partNumber] 
@BuiltValue()
abstract class CompletedPartInput implements Built<CompletedPartInput, CompletedPartInputBuilder> {
  @BuiltValueField(wireName: r'etag')
  String get etag;

  @BuiltValueField(wireName: r'part_number')
  int get partNumber;

  CompletedPartInput._();

  factory CompletedPartInput([void updates(CompletedPartInputBuilder b)]) = _$CompletedPartInput;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CompletedPartInputBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CompletedPartInput> get serializer => _$CompletedPartInputSerializer();
}

class _$CompletedPartInputSerializer implements PrimitiveSerializer<CompletedPartInput> {
  @override
  final Iterable<Type> types = const [CompletedPartInput, _$CompletedPartInput];

  @override
  final String wireName = r'CompletedPartInput';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CompletedPartInput object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'etag';
    yield serializers.serialize(
      object.etag,
      specifiedType: const FullType(String),
    );
    yield r'part_number';
    yield serializers.serialize(
      object.partNumber,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    CompletedPartInput object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required CompletedPartInputBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'etag':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.etag = valueDes;
          break;
        case r'part_number':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.partNumber = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  CompletedPartInput deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CompletedPartInputBuilder();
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


