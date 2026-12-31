//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:reelvani_api/src/model/render_output_response.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'generate_response.g.dart';

/// GenerateResponse
///
/// Properties:
/// * [businessId] 
/// * [createdAt] 
/// * [jobId] 
/// * [outputs] 
/// * [planCode] 
/// * [progressPct] 
/// * [projectId] 
/// * [queuePosition] 
/// * [reassurance] 
/// * [stage] 
/// * [state] 
/// * [watermarkFree] 
@BuiltValue()
abstract class GenerateResponse implements Built<GenerateResponse, GenerateResponseBuilder> {
  @BuiltValueField(wireName: r'business_id')
  String get businessId;

  @BuiltValueField(wireName: r'created_at')
  DateTime get createdAt;

  @BuiltValueField(wireName: r'job_id')
  String get jobId;

  @BuiltValueField(wireName: r'outputs')
  BuiltList<RenderOutputResponse> get outputs;

  @BuiltValueField(wireName: r'plan_code')
  String get planCode;

  @BuiltValueField(wireName: r'progress_pct')
  int get progressPct;

  @BuiltValueField(wireName: r'project_id')
  String get projectId;

  @BuiltValueField(wireName: r'queue_position')
  int? get queuePosition;

  @BuiltValueField(wireName: r'reassurance')
  String? get reassurance;

  @BuiltValueField(wireName: r'stage')
  String? get stage;

  @BuiltValueField(wireName: r'state')
  GenerateResponseStateEnum get state;
  // enum stateEnum {  queued,  running,  partial,  done,  failed,  cancelled,  };

  @BuiltValueField(wireName: r'watermark_free')
  bool get watermarkFree;

  GenerateResponse._();

  factory GenerateResponse([void updates(GenerateResponseBuilder b)]) = _$GenerateResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(GenerateResponseBuilder b) => b
      ..reassurance = 'Nothing posts without your approval. Easy undo anytime.';

  @BuiltValueSerializer(custom: true)
  static Serializer<GenerateResponse> get serializer => _$GenerateResponseSerializer();
}

class _$GenerateResponseSerializer implements PrimitiveSerializer<GenerateResponse> {
  @override
  final Iterable<Type> types = const [GenerateResponse, _$GenerateResponse];

  @override
  final String wireName = r'GenerateResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    GenerateResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'business_id';
    yield serializers.serialize(
      object.businessId,
      specifiedType: const FullType(String),
    );
    yield r'created_at';
    yield serializers.serialize(
      object.createdAt,
      specifiedType: const FullType(DateTime),
    );
    yield r'job_id';
    yield serializers.serialize(
      object.jobId,
      specifiedType: const FullType(String),
    );
    yield r'outputs';
    yield serializers.serialize(
      object.outputs,
      specifiedType: const FullType(BuiltList, [FullType(RenderOutputResponse)]),
    );
    yield r'plan_code';
    yield serializers.serialize(
      object.planCode,
      specifiedType: const FullType(String),
    );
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
    if (object.reassurance != null) {
      yield r'reassurance';
      yield serializers.serialize(
        object.reassurance,
        specifiedType: const FullType(String),
      );
    }
    if (object.stage != null) {
      yield r'stage';
      yield serializers.serialize(
        object.stage,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'state';
    yield serializers.serialize(
      object.state,
      specifiedType: const FullType(GenerateResponseStateEnum),
    );
    yield r'watermark_free';
    yield serializers.serialize(
      object.watermarkFree,
      specifiedType: const FullType(bool),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    GenerateResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required GenerateResponseBuilder result,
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
        case r'created_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.createdAt = valueDes;
          break;
        case r'job_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.jobId = valueDes;
          break;
        case r'outputs':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(RenderOutputResponse)]),
          ) as BuiltList<RenderOutputResponse>;
          result.outputs.replace(valueDes);
          break;
        case r'plan_code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.planCode = valueDes;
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
        case r'reassurance':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.reassurance = valueDes;
          break;
        case r'stage':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.stage = valueDes;
          break;
        case r'state':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(GenerateResponseStateEnum),
          ) as GenerateResponseStateEnum;
          result.state = valueDes;
          break;
        case r'watermark_free':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.watermarkFree = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  GenerateResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = GenerateResponseBuilder();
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


class GenerateResponseStateEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'queued')
  static const GenerateResponseStateEnum queued = _$generateResponseStateEnum_queued;
  @BuiltValueEnumConst(wireName: r'running')
  static const GenerateResponseStateEnum running = _$generateResponseStateEnum_running;
  @BuiltValueEnumConst(wireName: r'partial')
  static const GenerateResponseStateEnum partial = _$generateResponseStateEnum_partial;
  @BuiltValueEnumConst(wireName: r'done')
  static const GenerateResponseStateEnum done = _$generateResponseStateEnum_done;
  @BuiltValueEnumConst(wireName: r'failed')
  static const GenerateResponseStateEnum failed = _$generateResponseStateEnum_failed;
  @BuiltValueEnumConst(wireName: r'cancelled')
  static const GenerateResponseStateEnum cancelled = _$generateResponseStateEnum_cancelled;

  static Serializer<GenerateResponseStateEnum> get serializer => _$generateResponseStateEnumSerializer;

  const GenerateResponseStateEnum._(String name): super(name);

  static BuiltSet<GenerateResponseStateEnum> get values => _$generateResponseStateEnumValues;
  static GenerateResponseStateEnum valueOf(String name) => _$generateResponseStateEnumValueOf(name);
}

