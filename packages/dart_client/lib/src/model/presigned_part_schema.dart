//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'presigned_part_schema.g.dart';

/// PresignedPartSchema
///
/// Properties:
/// * [partNumber] 
/// * [url] 
@BuiltValue()
abstract class PresignedPartSchema implements Built<PresignedPartSchema, PresignedPartSchemaBuilder> {
  @BuiltValueField(wireName: r'part_number')
  int get partNumber;

  @BuiltValueField(wireName: r'url')
  String get url;

  PresignedPartSchema._();

  factory PresignedPartSchema([void updates(PresignedPartSchemaBuilder b)]) = _$PresignedPartSchema;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PresignedPartSchemaBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PresignedPartSchema> get serializer => _$PresignedPartSchemaSerializer();
}

class _$PresignedPartSchemaSerializer implements PrimitiveSerializer<PresignedPartSchema> {
  @override
  final Iterable<Type> types = const [PresignedPartSchema, _$PresignedPartSchema];

  @override
  final String wireName = r'PresignedPartSchema';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PresignedPartSchema object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'part_number';
    yield serializers.serialize(
      object.partNumber,
      specifiedType: const FullType(int),
    );
    yield r'url';
    yield serializers.serialize(
      object.url,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    PresignedPartSchema object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PresignedPartSchemaBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'part_number':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.partNumber = valueDes;
          break;
        case r'url':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.url = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  PresignedPartSchema deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PresignedPartSchemaBuilder();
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


