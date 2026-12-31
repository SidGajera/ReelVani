//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:reelvani_api/src/model/policy_finding_response.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'policy_check_response.g.dart';

/// PolicyCheckResponse
///
/// Properties:
/// * [blocksExport] 
/// * [checkedAt] 
/// * [findings] 
/// * [id] 
/// * [projectId] 
/// * [reassurance] 
/// * [result] 
@BuiltValue()
abstract class PolicyCheckResponse implements Built<PolicyCheckResponse, PolicyCheckResponseBuilder> {
  @BuiltValueField(wireName: r'blocks_export')
  bool get blocksExport;

  @BuiltValueField(wireName: r'checked_at')
  DateTime get checkedAt;

  @BuiltValueField(wireName: r'findings')
  BuiltList<PolicyFindingResponse> get findings;

  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'project_id')
  String get projectId;

  @BuiltValueField(wireName: r'reassurance')
  String? get reassurance;

  @BuiltValueField(wireName: r'result')
  PolicyCheckResponseResultEnum get result;
  // enum resultEnum {  clear,  warn,  block,  };

  PolicyCheckResponse._();

  factory PolicyCheckResponse([void updates(PolicyCheckResponseBuilder b)]) = _$PolicyCheckResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PolicyCheckResponseBuilder b) => b
      ..reassurance = 'Nothing posts without your approval. Easy undo anytime.';

  @BuiltValueSerializer(custom: true)
  static Serializer<PolicyCheckResponse> get serializer => _$PolicyCheckResponseSerializer();
}

class _$PolicyCheckResponseSerializer implements PrimitiveSerializer<PolicyCheckResponse> {
  @override
  final Iterable<Type> types = const [PolicyCheckResponse, _$PolicyCheckResponse];

  @override
  final String wireName = r'PolicyCheckResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PolicyCheckResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'blocks_export';
    yield serializers.serialize(
      object.blocksExport,
      specifiedType: const FullType(bool),
    );
    yield r'checked_at';
    yield serializers.serialize(
      object.checkedAt,
      specifiedType: const FullType(DateTime),
    );
    yield r'findings';
    yield serializers.serialize(
      object.findings,
      specifiedType: const FullType(BuiltList, [FullType(PolicyFindingResponse)]),
    );
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'project_id';
    yield serializers.serialize(
      object.projectId,
      specifiedType: const FullType(String),
    );
    if (object.reassurance != null) {
      yield r'reassurance';
      yield serializers.serialize(
        object.reassurance,
        specifiedType: const FullType(String),
      );
    }
    yield r'result';
    yield serializers.serialize(
      object.result,
      specifiedType: const FullType(PolicyCheckResponseResultEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    PolicyCheckResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PolicyCheckResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'blocks_export':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.blocksExport = valueDes;
          break;
        case r'checked_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.checkedAt = valueDes;
          break;
        case r'findings':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(PolicyFindingResponse)]),
          ) as BuiltList<PolicyFindingResponse>;
          result.findings.replace(valueDes);
          break;
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'project_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.projectId = valueDes;
          break;
        case r'reassurance':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.reassurance = valueDes;
          break;
        case r'result':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(PolicyCheckResponseResultEnum),
          ) as PolicyCheckResponseResultEnum;
          result.result = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  PolicyCheckResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PolicyCheckResponseBuilder();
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


class PolicyCheckResponseResultEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'clear')
  static const PolicyCheckResponseResultEnum clear = _$policyCheckResponseResultEnum_clear;
  @BuiltValueEnumConst(wireName: r'warn')
  static const PolicyCheckResponseResultEnum warn = _$policyCheckResponseResultEnum_warn;
  @BuiltValueEnumConst(wireName: r'block')
  static const PolicyCheckResponseResultEnum block = _$policyCheckResponseResultEnum_block;

  static Serializer<PolicyCheckResponseResultEnum> get serializer => _$policyCheckResponseResultEnumSerializer;

  const PolicyCheckResponseResultEnum._(String name): super(name);

  static BuiltSet<PolicyCheckResponseResultEnum> get values => _$policyCheckResponseResultEnumValues;
  static PolicyCheckResponseResultEnum valueOf(String name) => _$policyCheckResponseResultEnumValueOf(name);
}

