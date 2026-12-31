//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:reelvani_api/src/model/edl_document.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'edl_state_response.g.dart';

/// EdlStateResponse
///
/// Properties:
/// * [edl] 
/// * [edlVersion] 
/// * [projectId] 
@BuiltValue()
abstract class EdlStateResponse implements Built<EdlStateResponse, EdlStateResponseBuilder> {
  @BuiltValueField(wireName: r'edl')
  EdlDocument get edl;

  @BuiltValueField(wireName: r'edl_version')
  int get edlVersion;

  @BuiltValueField(wireName: r'project_id')
  String get projectId;

  EdlStateResponse._();

  factory EdlStateResponse([void updates(EdlStateResponseBuilder b)]) = _$EdlStateResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(EdlStateResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<EdlStateResponse> get serializer => _$EdlStateResponseSerializer();
}

class _$EdlStateResponseSerializer implements PrimitiveSerializer<EdlStateResponse> {
  @override
  final Iterable<Type> types = const [EdlStateResponse, _$EdlStateResponse];

  @override
  final String wireName = r'EdlStateResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    EdlStateResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'edl';
    yield serializers.serialize(
      object.edl,
      specifiedType: const FullType(EdlDocument),
    );
    yield r'edl_version';
    yield serializers.serialize(
      object.edlVersion,
      specifiedType: const FullType(int),
    );
    yield r'project_id';
    yield serializers.serialize(
      object.projectId,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    EdlStateResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required EdlStateResponseBuilder result,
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
        case r'edl_version':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.edlVersion = valueDes;
          break;
        case r'project_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.projectId = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  EdlStateResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = EdlStateResponseBuilder();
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


