//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'policy_finding_response.g.dart';

/// PolicyFindingResponse
///
/// Properties:
/// * [category] 
/// * [code] 
/// * [matchedText] 
/// * [message] 
/// * [severity] 
/// * [suggestion] 
/// * [title] 
@BuiltValue()
abstract class PolicyFindingResponse implements Built<PolicyFindingResponse, PolicyFindingResponseBuilder> {
  @BuiltValueField(wireName: r'category')
  PolicyFindingResponseCategoryEnum get category;
  // enum categoryEnum {  music_licence,  risky_claim,  customer_blame,  face_lock,  };

  @BuiltValueField(wireName: r'code')
  String get code;

  @BuiltValueField(wireName: r'matched_text')
  String? get matchedText;

  @BuiltValueField(wireName: r'message')
  String get message;

  @BuiltValueField(wireName: r'severity')
  PolicyFindingResponseSeverityEnum get severity;
  // enum severityEnum {  warn,  block,  };

  @BuiltValueField(wireName: r'suggestion')
  String get suggestion;

  @BuiltValueField(wireName: r'title')
  String get title;

  PolicyFindingResponse._();

  factory PolicyFindingResponse([void updates(PolicyFindingResponseBuilder b)]) = _$PolicyFindingResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PolicyFindingResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PolicyFindingResponse> get serializer => _$PolicyFindingResponseSerializer();
}

class _$PolicyFindingResponseSerializer implements PrimitiveSerializer<PolicyFindingResponse> {
  @override
  final Iterable<Type> types = const [PolicyFindingResponse, _$PolicyFindingResponse];

  @override
  final String wireName = r'PolicyFindingResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PolicyFindingResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'category';
    yield serializers.serialize(
      object.category,
      specifiedType: const FullType(PolicyFindingResponseCategoryEnum),
    );
    yield r'code';
    yield serializers.serialize(
      object.code,
      specifiedType: const FullType(String),
    );
    if (object.matchedText != null) {
      yield r'matched_text';
      yield serializers.serialize(
        object.matchedText,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'message';
    yield serializers.serialize(
      object.message,
      specifiedType: const FullType(String),
    );
    yield r'severity';
    yield serializers.serialize(
      object.severity,
      specifiedType: const FullType(PolicyFindingResponseSeverityEnum),
    );
    yield r'suggestion';
    yield serializers.serialize(
      object.suggestion,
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
    PolicyFindingResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PolicyFindingResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'category':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(PolicyFindingResponseCategoryEnum),
          ) as PolicyFindingResponseCategoryEnum;
          result.category = valueDes;
          break;
        case r'code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.code = valueDes;
          break;
        case r'matched_text':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.matchedText = valueDes;
          break;
        case r'message':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.message = valueDes;
          break;
        case r'severity':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(PolicyFindingResponseSeverityEnum),
          ) as PolicyFindingResponseSeverityEnum;
          result.severity = valueDes;
          break;
        case r'suggestion':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.suggestion = valueDes;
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
  PolicyFindingResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PolicyFindingResponseBuilder();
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


class PolicyFindingResponseCategoryEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'music_licence')
  static const PolicyFindingResponseCategoryEnum musicLicence = _$policyFindingResponseCategoryEnum_musicLicence;
  @BuiltValueEnumConst(wireName: r'risky_claim')
  static const PolicyFindingResponseCategoryEnum riskyClaim = _$policyFindingResponseCategoryEnum_riskyClaim;
  @BuiltValueEnumConst(wireName: r'customer_blame')
  static const PolicyFindingResponseCategoryEnum customerBlame = _$policyFindingResponseCategoryEnum_customerBlame;
  @BuiltValueEnumConst(wireName: r'face_lock')
  static const PolicyFindingResponseCategoryEnum faceLock = _$policyFindingResponseCategoryEnum_faceLock;

  static Serializer<PolicyFindingResponseCategoryEnum> get serializer => _$policyFindingResponseCategoryEnumSerializer;

  const PolicyFindingResponseCategoryEnum._(String name): super(name);

  static BuiltSet<PolicyFindingResponseCategoryEnum> get values => _$policyFindingResponseCategoryEnumValues;
  static PolicyFindingResponseCategoryEnum valueOf(String name) => _$policyFindingResponseCategoryEnumValueOf(name);
}

class PolicyFindingResponseSeverityEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'warn')
  static const PolicyFindingResponseSeverityEnum warn = _$policyFindingResponseSeverityEnum_warn;
  @BuiltValueEnumConst(wireName: r'block')
  static const PolicyFindingResponseSeverityEnum block = _$policyFindingResponseSeverityEnum_block;

  static Serializer<PolicyFindingResponseSeverityEnum> get serializer => _$policyFindingResponseSeverityEnumSerializer;

  const PolicyFindingResponseSeverityEnum._(String name): super(name);

  static BuiltSet<PolicyFindingResponseSeverityEnum> get values => _$policyFindingResponseSeverityEnumValues;
  static PolicyFindingResponseSeverityEnum valueOf(String name) => _$policyFindingResponseSeverityEnumValueOf(name);
}

