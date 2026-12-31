//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:reelvani_api/src/model/edl_document.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'project_response.g.dart';

/// ProjectResponse
///
/// Properties:
/// * [businessId] 
/// * [edl] 
/// * [edlVersion] 
/// * [projectId] 
/// * [status] 
/// * [title] 
@BuiltValue()
abstract class ProjectResponse implements Built<ProjectResponse, ProjectResponseBuilder> {
  @BuiltValueField(wireName: r'business_id')
  String get businessId;

  @BuiltValueField(wireName: r'edl')
  EdlDocument get edl;

  @BuiltValueField(wireName: r'edl_version')
  int get edlVersion;

  @BuiltValueField(wireName: r'project_id')
  String get projectId;

  @BuiltValueField(wireName: r'status')
  String get status;

  @BuiltValueField(wireName: r'title')
  String get title;

  ProjectResponse._();

  factory ProjectResponse([void updates(ProjectResponseBuilder b)]) = _$ProjectResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ProjectResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ProjectResponse> get serializer => _$ProjectResponseSerializer();
}

class _$ProjectResponseSerializer implements PrimitiveSerializer<ProjectResponse> {
  @override
  final Iterable<Type> types = const [ProjectResponse, _$ProjectResponse];

  @override
  final String wireName = r'ProjectResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ProjectResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'business_id';
    yield serializers.serialize(
      object.businessId,
      specifiedType: const FullType(String),
    );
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
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(String),
    );
    yield r'title';
    yield serializers.serialize(
      object.title,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ProjectResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ProjectResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'business_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.businessId = valueDes;
          break;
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
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.status = valueDes;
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
  ProjectResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ProjectResponseBuilder();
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


