//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/json_object.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'job_create_body.g.dart';

/// JobCreateBody
///
/// Properties:
/// * [idempotencyKey] 
/// * [optionsJson] 
/// * [projectId] 
/// * [queue] 
@BuiltValue()
abstract class JobCreateBody implements Built<JobCreateBody, JobCreateBodyBuilder> {
  @BuiltValueField(wireName: r'idempotency_key')
  String get idempotencyKey;

  @BuiltValueField(wireName: r'options_json')
  BuiltMap<String, JsonObject?>? get optionsJson;

  @BuiltValueField(wireName: r'project_id')
  String get projectId;

  @BuiltValueField(wireName: r'queue')
  JobCreateBodyQueueEnum? get queue;
  // enum queueEnum {  media,  asr,  render,  };

  JobCreateBody._();

  factory JobCreateBody([void updates(JobCreateBodyBuilder b)]) = _$JobCreateBody;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(JobCreateBodyBuilder b) => b
      ..queue = JobCreateBodyQueueEnum.valueOf('render');

  @BuiltValueSerializer(custom: true)
  static Serializer<JobCreateBody> get serializer => _$JobCreateBodySerializer();
}

class _$JobCreateBodySerializer implements PrimitiveSerializer<JobCreateBody> {
  @override
  final Iterable<Type> types = const [JobCreateBody, _$JobCreateBody];

  @override
  final String wireName = r'JobCreateBody';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    JobCreateBody object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'idempotency_key';
    yield serializers.serialize(
      object.idempotencyKey,
      specifiedType: const FullType(String),
    );
    if (object.optionsJson != null) {
      yield r'options_json';
      yield serializers.serialize(
        object.optionsJson,
        specifiedType: const FullType(BuiltMap, [FullType(String), FullType.nullable(JsonObject)]),
      );
    }
    yield r'project_id';
    yield serializers.serialize(
      object.projectId,
      specifiedType: const FullType(String),
    );
    if (object.queue != null) {
      yield r'queue';
      yield serializers.serialize(
        object.queue,
        specifiedType: const FullType(JobCreateBodyQueueEnum),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    JobCreateBody object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required JobCreateBodyBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'idempotency_key':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.idempotencyKey = valueDes;
          break;
        case r'options_json':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltMap, [FullType(String), FullType.nullable(JsonObject)]),
          ) as BuiltMap<String, JsonObject?>?;
          if (valueDes == null) continue;
          result.optionsJson.replace(valueDes);
          break;
        case r'project_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.projectId = valueDes;
          break;
        case r'queue':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(JobCreateBodyQueueEnum),
          ) as JobCreateBodyQueueEnum?;
          if (valueDes == null) continue;
          result.queue = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  JobCreateBody deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = JobCreateBodyBuilder();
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


class JobCreateBodyQueueEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'media')
  static const JobCreateBodyQueueEnum media = _$jobCreateBodyQueueEnum_media;
  @BuiltValueEnumConst(wireName: r'asr')
  static const JobCreateBodyQueueEnum asr = _$jobCreateBodyQueueEnum_asr;
  @BuiltValueEnumConst(wireName: r'render')
  static const JobCreateBodyQueueEnum render = _$jobCreateBodyQueueEnum_render;

  static Serializer<JobCreateBodyQueueEnum> get serializer => _$jobCreateBodyQueueEnumSerializer;

  const JobCreateBodyQueueEnum._(String name): super(name);

  static BuiltSet<JobCreateBodyQueueEnum> get values => _$jobCreateBodyQueueEnumValues;
  static JobCreateBodyQueueEnum valueOf(String name) => _$jobCreateBodyQueueEnumValueOf(name);
}

