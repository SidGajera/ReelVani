//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'retry_failed_response.g.dart';

/// RetryFailedResponse
///
/// Properties:
/// * [jobId] 
/// * [keptDoneCount] 
/// * [retriedOutputIds] 
/// * [state] 
@BuiltValue()
abstract class RetryFailedResponse implements Built<RetryFailedResponse, RetryFailedResponseBuilder> {
  @BuiltValueField(wireName: r'job_id')
  String get jobId;

  @BuiltValueField(wireName: r'kept_done_count')
  int get keptDoneCount;

  @BuiltValueField(wireName: r'retried_output_ids')
  BuiltList<String> get retriedOutputIds;

  @BuiltValueField(wireName: r'state')
  RetryFailedResponseStateEnum get state;
  // enum stateEnum {  queued,  running,  partial,  done,  failed,  cancelled,  };

  RetryFailedResponse._();

  factory RetryFailedResponse([void updates(RetryFailedResponseBuilder b)]) = _$RetryFailedResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(RetryFailedResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<RetryFailedResponse> get serializer => _$RetryFailedResponseSerializer();
}

class _$RetryFailedResponseSerializer implements PrimitiveSerializer<RetryFailedResponse> {
  @override
  final Iterable<Type> types = const [RetryFailedResponse, _$RetryFailedResponse];

  @override
  final String wireName = r'RetryFailedResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    RetryFailedResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'job_id';
    yield serializers.serialize(
      object.jobId,
      specifiedType: const FullType(String),
    );
    yield r'kept_done_count';
    yield serializers.serialize(
      object.keptDoneCount,
      specifiedType: const FullType(int),
    );
    yield r'retried_output_ids';
    yield serializers.serialize(
      object.retriedOutputIds,
      specifiedType: const FullType(BuiltList, [FullType(String)]),
    );
    yield r'state';
    yield serializers.serialize(
      object.state,
      specifiedType: const FullType(RetryFailedResponseStateEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    RetryFailedResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required RetryFailedResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'job_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.jobId = valueDes;
          break;
        case r'kept_done_count':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.keptDoneCount = valueDes;
          break;
        case r'retried_output_ids':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.retriedOutputIds.replace(valueDes);
          break;
        case r'state':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(RetryFailedResponseStateEnum),
          ) as RetryFailedResponseStateEnum;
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
  RetryFailedResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = RetryFailedResponseBuilder();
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


class RetryFailedResponseStateEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'queued')
  static const RetryFailedResponseStateEnum queued = _$retryFailedResponseStateEnum_queued;
  @BuiltValueEnumConst(wireName: r'running')
  static const RetryFailedResponseStateEnum running = _$retryFailedResponseStateEnum_running;
  @BuiltValueEnumConst(wireName: r'partial')
  static const RetryFailedResponseStateEnum partial = _$retryFailedResponseStateEnum_partial;
  @BuiltValueEnumConst(wireName: r'done')
  static const RetryFailedResponseStateEnum done = _$retryFailedResponseStateEnum_done;
  @BuiltValueEnumConst(wireName: r'failed')
  static const RetryFailedResponseStateEnum failed = _$retryFailedResponseStateEnum_failed;
  @BuiltValueEnumConst(wireName: r'cancelled')
  static const RetryFailedResponseStateEnum cancelled = _$retryFailedResponseStateEnum_cancelled;

  static Serializer<RetryFailedResponseStateEnum> get serializer => _$retryFailedResponseStateEnumSerializer;

  const RetryFailedResponseStateEnum._(String name): super(name);

  static BuiltSet<RetryFailedResponseStateEnum> get values => _$retryFailedResponseStateEnumValues;
  static RetryFailedResponseStateEnum valueOf(String name) => _$retryFailedResponseStateEnumValueOf(name);
}

