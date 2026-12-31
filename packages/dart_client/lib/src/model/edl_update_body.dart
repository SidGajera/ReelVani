//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:reelvani_api/src/model/edl_document.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'edl_update_body.g.dart';

/// EdlUpdateBody
///
/// Properties:
/// * [edl] 
/// * [expectedEdlVersion] 
@BuiltValue()
abstract class EdlUpdateBody implements Built<EdlUpdateBody, EdlUpdateBodyBuilder> {
  @BuiltValueField(wireName: r'edl')
  EdlDocument get edl;

  @BuiltValueField(wireName: r'expected_edl_version')
  int get expectedEdlVersion;

  EdlUpdateBody._();

  factory EdlUpdateBody([void updates(EdlUpdateBodyBuilder b)]) = _$EdlUpdateBody;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(EdlUpdateBodyBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<EdlUpdateBody> get serializer => _$EdlUpdateBodySerializer();
}

class _$EdlUpdateBodySerializer implements PrimitiveSerializer<EdlUpdateBody> {
  @override
  final Iterable<Type> types = const [EdlUpdateBody, _$EdlUpdateBody];

  @override
  final String wireName = r'EdlUpdateBody';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    EdlUpdateBody object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'edl';
    yield serializers.serialize(
      object.edl,
      specifiedType: const FullType(EdlDocument),
    );
    yield r'expected_edl_version';
    yield serializers.serialize(
      object.expectedEdlVersion,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    EdlUpdateBody object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required EdlUpdateBodyBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'edl':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(EdlDocument),
          ) as EdlDocument;
          result.edl.replace(valueDes);
          break;
        case r'expected_edl_version':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.expectedEdlVersion = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  EdlUpdateBody deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = EdlUpdateBodyBuilder();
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


