//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'analyze_response.g.dart';

/// AnalyzeResponse
///
/// Properties:
/// * [jobId] 
/// * [projectId] 
/// * [status] 
@BuiltValue()
abstract class AnalyzeResponse implements Built<AnalyzeResponse, AnalyzeResponseBuilder> {
  @BuiltValueField(wireName: r'job_id')
  String get jobId;

  @BuiltValueField(wireName: r'project_id')
  String get projectId;

  @BuiltValueField(wireName: r'status')
  AnalyzeResponseStatusEnum? get status;
  // enum statusEnum {  queued,  };

  AnalyzeResponse._();

  factory AnalyzeResponse([void updates(AnalyzeResponseBuilder b)]) = _$AnalyzeResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AnalyzeResponseBuilder b) => b
      ..status = AnalyzeResponseStatusEnum.valueOf('queued');

  @BuiltValueSerializer(custom: true)
  static Serializer<AnalyzeResponse> get serializer => _$AnalyzeResponseSerializer();
}

class _$AnalyzeResponseSerializer implements PrimitiveSerializer<AnalyzeResponse> {
  @override
  final Iterable<Type> types = const [AnalyzeResponse, _$AnalyzeResponse];

  @override
  final String wireName = r'AnalyzeResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AnalyzeResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'job_id';
    yield serializers.serialize(
      object.jobId,
      specifiedType: const FullType(String),
    );
    yield r'project_id';
    yield serializers.serialize(
      object.projectId,
      specifiedType: const FullType(String),
    );
    if (object.status != null) {
      yield r'status';
      yield serializers.serialize(
        object.status,
        specifiedType: const FullType(AnalyzeResponseStatusEnum),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    AnalyzeResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AnalyzeResponseBuilder result,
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
            specifiedType: const FullType.nullable(AnalyzeResponseStatusEnum),
          ) as AnalyzeResponseStatusEnum?;
          if (valueDes == null) continue;
          result.status = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AnalyzeResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AnalyzeResponseBuilder();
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


class AnalyzeResponseStatusEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'queued')
  static const AnalyzeResponseStatusEnum queued = _$analyzeResponseStatusEnum_queued;

  static Serializer<AnalyzeResponseStatusEnum> get serializer => _$analyzeResponseStatusEnumSerializer;

  const AnalyzeResponseStatusEnum._(String name): super(name);

  static BuiltSet<AnalyzeResponseStatusEnum> get values => _$analyzeResponseStatusEnumValues;
  static AnalyzeResponseStatusEnum valueOf(String name) => _$analyzeResponseStatusEnumValueOf(name);
}

