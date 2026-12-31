//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'policy_rule_body.g.dart';

/// PolicyRuleBody
///
/// Properties:
/// * [active] 
/// * [category] 
/// * [code] 
/// * [message] 
/// * [pattern] 
/// * [severity] 
/// * [suggestion] 
/// * [title] 
@BuiltValue()
abstract class PolicyRuleBody implements Built<PolicyRuleBody, PolicyRuleBodyBuilder> {
  @BuiltValueField(wireName: r'active')
  bool? get active;

  @BuiltValueField(wireName: r'category')
  String get category;

  @BuiltValueField(wireName: r'code')
  String get code;

  @BuiltValueField(wireName: r'message')
  String get message;

  @BuiltValueField(wireName: r'pattern')
  String get pattern;

  @BuiltValueField(wireName: r'severity')
  PolicyRuleBodySeverityEnum get severity;
  // enum severityEnum {  warn,  block,  };

  @BuiltValueField(wireName: r'suggestion')
  String get suggestion;

  @BuiltValueField(wireName: r'title')
  String get title;

  PolicyRuleBody._();

  factory PolicyRuleBody([void updates(PolicyRuleBodyBuilder b)]) = _$PolicyRuleBody;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PolicyRuleBodyBuilder b) => b
      ..active = true;

  @BuiltValueSerializer(custom: true)
  static Serializer<PolicyRuleBody> get serializer => _$PolicyRuleBodySerializer();
}

class _$PolicyRuleBodySerializer implements PrimitiveSerializer<PolicyRuleBody> {
  @override
  final Iterable<Type> types = const [PolicyRuleBody, _$PolicyRuleBody];

  @override
  final String wireName = r'PolicyRuleBody';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PolicyRuleBody object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.active != null) {
      yield r'active';
      yield serializers.serialize(
        object.active,
        specifiedType: const FullType(bool),
      );
    }
    yield r'category';
    yield serializers.serialize(
      object.category,
      specifiedType: const FullType(String),
    );
    yield r'code';
    yield serializers.serialize(
      object.code,
      specifiedType: const FullType(String),
    );
    yield r'message';
    yield serializers.serialize(
      object.message,
      specifiedType: const FullType(String),
    );
    yield r'pattern';
    yield serializers.serialize(
      object.pattern,
      specifiedType: const FullType(String),
    );
    yield r'severity';
    yield serializers.serialize(
      object.severity,
      specifiedType: const FullType(PolicyRuleBodySeverityEnum),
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
    PolicyRuleBody object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PolicyRuleBodyBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'active':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.active = valueDes;
          break;
        case r'category':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.category = valueDes;
          break;
        case r'code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.code = valueDes;
          break;
        case r'message':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.message = valueDes;
          break;
        case r'pattern':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.pattern = valueDes;
          break;
        case r'severity':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(PolicyRuleBodySeverityEnum),
          ) as PolicyRuleBodySeverityEnum;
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
  PolicyRuleBody deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PolicyRuleBodyBuilder();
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


class PolicyRuleBodySeverityEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'warn')
  static const PolicyRuleBodySeverityEnum warn = _$policyRuleBodySeverityEnum_warn;
  @BuiltValueEnumConst(wireName: r'block')
  static const PolicyRuleBodySeverityEnum block = _$policyRuleBodySeverityEnum_block;

  static Serializer<PolicyRuleBodySeverityEnum> get serializer => _$policyRuleBodySeverityEnumSerializer;

  const PolicyRuleBodySeverityEnum._(String name): super(name);

  static BuiltSet<PolicyRuleBodySeverityEnum> get values => _$policyRuleBodySeverityEnumValues;
  static PolicyRuleBodySeverityEnum valueOf(String name) => _$policyRuleBodySeverityEnumValueOf(name);
}

