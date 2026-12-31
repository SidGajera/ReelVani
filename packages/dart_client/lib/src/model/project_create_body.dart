//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:reelvani_api/src/model/edl_document.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'project_create_body.g.dart';

/// ProjectCreateBody
///
/// Properties:
/// * [edl] 
/// * [title] 
@BuiltValue()
abstract class ProjectCreateBody implements Built<ProjectCreateBody, ProjectCreateBodyBuilder> {
  @BuiltValueField(wireName: r'edl')
  EdlDocument? get edl;

  @BuiltValueField(wireName: r'title')
  String get title;

  ProjectCreateBody._();

  factory ProjectCreateBody([void updates(ProjectCreateBodyBuilder b)]) = _$ProjectCreateBody;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ProjectCreateBodyBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ProjectCreateBody> get serializer => _$ProjectCreateBodySerializer();
}

class _$ProjectCreateBodySerializer implements PrimitiveSerializer<ProjectCreateBody> {
  @override
  final Iterable<Type> types = const [ProjectCreateBody, _$ProjectCreateBody];

  @override
  final String wireName = r'ProjectCreateBody';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ProjectCreateBody object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.edl != null) {
      yield r'edl';
      yield serializers.serialize(
        object.edl,
        specifiedType: const FullType(EdlDocument),
      );
    }
    yield r'title';
    yield serializers.serialize(
      object.title,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ProjectCreateBody object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ProjectCreateBodyBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'edl':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(EdlDocument),
          ) as EdlDocument?;
          if (valueDes == null) continue;
          result.edl.replace(valueDes);
          break;
        case r'title':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.title = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ProjectCreateBody deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ProjectCreateBodyBuilder();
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


