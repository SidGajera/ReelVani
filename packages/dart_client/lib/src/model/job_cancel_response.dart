//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'job_cancel_response.g.dart';

/// JobCancelResponse
///
/// Properties:
/// * [cancelRequested] 
/// * [id] 
/// * [keptExistingOutputs] 
/// * [state] 
@BuiltValue()
abstract class JobCancelResponse implements Built<JobCancelResponse, JobCancelResponseBuilder> {
  @BuiltValueField(wireName: r'cancel_requested')
  bool? get cancelRequested;

  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'kept_existing_outputs')
  bool? get keptExistingOutputs;

  @BuiltValueField(wireName: r'state')
  JobCancelResponseStateEnum get state;
  // enum stateEnum {  queued,  running,  partial,  done,  failed,  cancelled,  };

  JobCancelResponse._();

  factory JobCancelResponse([void updates(JobCancelResponseBuilder b)]) = _$JobCancelResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(JobCancelResponseBuilder b) => b
      ..cancelRequested = true
      ..keptExistingOutputs = true;

  @BuiltValueSerializer(custom: true)
  static Serializer<JobCancelResponse> get serializer => _$JobCancelResponseSerializer();
}

class _$JobCancelResponseSerializer implements PrimitiveSerializer<JobCancelResponse> {
  @override
  final Iterable<Type> types = const [JobCancelResponse, _$JobCancelResponse];

  @override
  final String wireName = r'JobCancelResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    JobCancelResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.cancelRequested != null) {
      yield r'cancel_requested';
      yield serializers.serialize(
        object.cancelRequested,
        specifiedType: const FullType(bool),
      );
    }
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    if (object.keptExistingOutputs != null) {
      yield r'kept_existing_outputs';
      yield serializers.serialize(
        object.keptExistingOutputs,
        specifiedType: const FullType(bool),
      );
    }
    yield r'state';
    yield serializers.serialize(
      object.state,
      specifiedType: const FullType(JobCancelResponseStateEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    JobCancelResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required JobCancelResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'cancel_requested':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.cancelRequested = valueDes;
          break;
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'kept_existing_outputs':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.keptExistingOutputs = valueDes;
          break;
        case r'state':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(JobCancelResponseStateEnum),
          ) as JobCancelResponseStateEnum;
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
  JobCancelResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = JobCancelResponseBuilder();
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


class JobCancelResponseStateEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'queued')
  static const JobCancelResponseStateEnum queued = _$jobCancelResponseStateEnum_queued;
  @BuiltValueEnumConst(wireName: r'running')
  static const JobCancelResponseStateEnum running = _$jobCancelResponseStateEnum_running;
  @BuiltValueEnumConst(wireName: r'partial')
  static const JobCancelResponseStateEnum partial = _$jobCancelResponseStateEnum_partial;
  @BuiltValueEnumConst(wireName: r'done')
  static const JobCancelResponseStateEnum done = _$jobCancelResponseStateEnum_done;
  @BuiltValueEnumConst(wireName: r'failed')
  static const JobCancelResponseStateEnum failed = _$jobCancelResponseStateEnum_failed;
  @BuiltValueEnumConst(wireName: r'cancelled')
  static const JobCancelResponseStateEnum cancelled = _$jobCancelResponseStateEnum_cancelled;

  static Serializer<JobCancelResponseStateEnum> get serializer => _$jobCancelResponseStateEnumSerializer;

  const JobCancelResponseStateEnum._(String name): super(name);

  static BuiltSet<JobCancelResponseStateEnum> get values => _$jobCancelResponseStateEnumValues;
  static JobCancelResponseStateEnum valueOf(String name) => _$jobCancelResponseStateEnumValueOf(name);
}

