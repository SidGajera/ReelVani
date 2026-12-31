//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'plan_change_body.g.dart';

/// PlanChangeBody
///
/// Properties:
/// * [planCode] 
/// * [reason] 
@BuiltValue()
abstract class PlanChangeBody implements Built<PlanChangeBody, PlanChangeBodyBuilder> {
  @BuiltValueField(wireName: r'plan_code')
  String get planCode;

  @BuiltValueField(wireName: r'reason')
  String get reason;

  PlanChangeBody._();

  factory PlanChangeBody([void updates(PlanChangeBodyBuilder b)]) = _$PlanChangeBody;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PlanChangeBodyBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PlanChangeBody> get serializer => _$PlanChangeBodySerializer();
}

class _$PlanChangeBodySerializer implements PrimitiveSerializer<PlanChangeBody> {
  @override
  final Iterable<Type> types = const [PlanChangeBody, _$PlanChangeBody];

  @override
  final String wireName = r'PlanChangeBody';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PlanChangeBody object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'plan_code';
    yield serializers.serialize(
      object.planCode,
      specifiedType: const FullType(String),
    );
    yield r'reason';
    yield serializers.serialize(
      object.reason,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    PlanChangeBody object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PlanChangeBodyBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'plan_code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.planCode = valueDes;
          break;
        case r'reason':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.reason = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  PlanChangeBody deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PlanChangeBodyBuilder();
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


