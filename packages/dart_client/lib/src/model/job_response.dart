//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:reelvani_api/src/model/job_output_item.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'job_response.g.dart';

/// JobResponse
///
/// Properties:
/// * [attempt] 
/// * [businessId] 
/// * [createdAt] 
/// * [errorCode] 
/// * [finishedAt] 
/// * [friendlyMessage] 
/// * [id] 
/// * [outputs] 
/// * [progressPct] 
/// * [projectId] 
/// * [queuePosition] 
/// * [stage] 
/// * [startedAt] 
/// * [state] 
@BuiltValue()
abstract class JobResponse implements Built<JobResponse, JobResponseBuilder> {
  @BuiltValueField(wireName: r'attempt')
  int get attempt;

  @BuiltValueField(wireName: r'business_id')
  String get businessId;

  @BuiltValueField(wireName: r'created_at')
  DateTime? get createdAt;

  @BuiltValueField(wireName: r'error_code')
  String? get errorCode;

  @BuiltValueField(wireName: r'finished_at')
  DateTime? get finishedAt;

  @BuiltValueField(wireName: r'friendly_message')
  String? get friendlyMessage;

  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'outputs')
  BuiltList<JobOutputItem>? get outputs;

  @BuiltValueField(wireName: r'progress_pct')
  int get progressPct;

  @BuiltValueField(wireName: r'project_id')
  String get projectId;

  @BuiltValueField(wireName: r'queue_position')
  int? get queuePosition;

  @BuiltValueField(wireName: r'stage')
  String? get stage;

  @BuiltValueField(wireName: r'started_at')
  DateTime? get startedAt;

  @BuiltValueField(wireName: r'state')
  JobResponseStateEnum get state;
  // enum stateEnum {  queued,  running,  partial,  done,  failed,  cancelled,  };

  JobResponse._();

  factory JobResponse([void updates(JobResponseBuilder b)]) = _$JobResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(JobResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<JobResponse> get serializer => _$JobResponseSerializer();
}

class _$JobResponseSerializer implements PrimitiveSerializer<JobResponse> {
  @override
  final Iterable<Type> types = const [JobResponse, _$JobResponse];

  @override
  final String wireName = r'JobResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    JobResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'attempt';
    yield serializers.serialize(
      object.attempt,
      specifiedType: const FullType(int),
    );
    yield r'business_id';
    yield serializers.serialize(
      object.businessId,
      specifiedType: const FullType(String),
    );
    if (object.createdAt != null) {
      yield r'created_at';
      yield serializers.serialize(
        object.createdAt,
        specifiedType: const FullType.nullable(DateTime),
      );
    }
    if (object.errorCode != null) {
      yield r'error_code';
      yield serializers.serialize(
        object.errorCode,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.finishedAt != null) {
      yield r'finished_at';
      yield serializers.serialize(
        object.finishedAt,
        specifiedType: const FullType.nullable(DateTime),
      );
    }
    if (object.friendlyMessage != null) {
      yield r'friendly_message';
      yield serializers.serialize(
        object.friendlyMessage,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    if (object.outputs != null) {
      yield r'outputs';
      yield serializers.serialize(
        object.outputs,
        specifiedType: const FullType(BuiltList, [FullType(JobOutputItem)]),
      );
    }
    yield r'progress_pct';
    yield serializers.serialize(
      object.progressPct,
      specifiedType: const FullType(int),
    );
    yield r'project_id';
    yield serializers.serialize(
      object.projectId,
      specifiedType: const FullType(String),
    );
    if (object.queuePosition != null) {
      yield r'queue_position';
      yield serializers.serialize(
        object.queuePosition,
        specifiedType: const FullType.nullable(int),
      );
    }
    if (object.stage != null) {
      yield r'stage';
      yield serializers.serialize(
        object.stage,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.startedAt != null) {
      yield r'started_at';
      yield serializers.serialize(
        object.startedAt,
        specifiedType: const FullType.nullable(DateTime),
      );
    }
    yield r'state';
    yield serializers.serialize(
      object.state,
      specifiedType: const FullType(JobResponseStateEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    JobResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required JobResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'attempt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.attempt = valueDes;
          break;
        case r'business_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.businessId = valueDes;
          break;
        case r'created_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.createdAt = valueDes;
          break;
        case r'error_code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.errorCode = valueDes;
          break;
        case r'finished_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.finishedAt = valueDes;
          break;
        case r'friendly_message':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.friendlyMessage = valueDes;
          break;
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'outputs':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(JobOutputItem)]),
          ) as BuiltList<JobOutputItem>?;
          if (valueDes == null) continue;
          result.outputs.replace(valueDes);
          break;
        case r'progress_pct':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.progressPct = valueDes;
          break;
        case r'project_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.projectId = valueDes;
          break;
        case r'queue_position':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.queuePosition = valueDes;
          break;
        case r'stage':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.stage = valueDes;
          break;
        case r'started_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.startedAt = valueDes;
          break;
        case r'state':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(JobResponseStateEnum),
          ) as JobResponseStateEnum;
          result.state = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  JobResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = JobResponseBuilder();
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


class JobResponseStateEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'queued')
  static const JobResponseStateEnum queued = _$jobResponseStateEnum_queued;
  @BuiltValueEnumConst(wireName: r'running')
  static const JobResponseStateEnum running = _$jobResponseStateEnum_running;
  @BuiltValueEnumConst(wireName: r'partial')
  static const JobResponseStateEnum partial = _$jobResponseStateEnum_partial;
  @BuiltValueEnumConst(wireName: r'done')
  static const JobResponseStateEnum done = _$jobResponseStateEnum_done;
  @BuiltValueEnumConst(wireName: r'failed')
  static const JobResponseStateEnum failed = _$jobResponseStateEnum_failed;
  @BuiltValueEnumConst(wireName: r'cancelled')
  static const JobResponseStateEnum cancelled = _$jobResponseStateEnum_cancelled;

  static Serializer<JobResponseStateEnum> get serializer => _$jobResponseStateEnumSerializer;

  const JobResponseStateEnum._(String name): super(name);

  static BuiltSet<JobResponseStateEnum> get values => _$jobResponseStateEnumValues;
  static JobResponseStateEnum valueOf(String name) => _$jobResponseStateEnumValueOf(name);
}

