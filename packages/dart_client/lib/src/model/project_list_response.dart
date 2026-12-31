//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:reelvani_api/src/model/project_list_item.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'project_list_response.g.dart';

/// ProjectListResponse
///
/// Properties:
/// * [items] 
@BuiltValue()
abstract class ProjectListResponse implements Built<ProjectListResponse, ProjectListResponseBuilder> {
  @BuiltValueField(wireName: r'items')
  BuiltList<ProjectListItem>? get items;

  ProjectListResponse._();

  factory ProjectListResponse([void updates(ProjectListResponseBuilder b)]) = _$ProjectListResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ProjectListResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ProjectListResponse> get serializer => _$ProjectListResponseSerializer();
}

class _$ProjectListResponseSerializer implements PrimitiveSerializer<ProjectListResponse> {
  @override
  final Iterable<Type> types = const [ProjectListResponse, _$ProjectListResponse];

  @override
  final String wireName = r'ProjectListResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ProjectListResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.items != null) {
      yield r'items';
      yield serializers.serialize(
        object.items,
        specifiedType: const FullType(BuiltList, [FullType(ProjectListItem)]),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ProjectListResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ProjectListResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(ProjectListItem)]),
          ) as BuiltList<ProjectListItem>?;
          if (valueDes == null) continue;
          result.items.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ProjectListResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ProjectListResponseBuilder();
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


