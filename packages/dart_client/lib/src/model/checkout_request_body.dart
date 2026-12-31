//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'checkout_request_body.g.dart';

/// Short checkout request. Zero card data ever touches our servers.
///
/// Properties:
/// * [planCode] 
@BuiltValue()
abstract class CheckoutRequestBody implements Built<CheckoutRequestBody, CheckoutRequestBodyBuilder> {
  @BuiltValueField(wireName: r'plan_code')
  CheckoutRequestBodyPlanCodeEnum? get planCode;
  // enum planCodeEnum {  studio,  };

  CheckoutRequestBody._();

  factory CheckoutRequestBody([void updates(CheckoutRequestBodyBuilder b)]) = _$CheckoutRequestBody;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CheckoutRequestBodyBuilder b) => b
      ..planCode = CheckoutRequestBodyPlanCodeEnum.valueOf('studio');

  @BuiltValueSerializer(custom: true)
  static Serializer<CheckoutRequestBody> get serializer => _$CheckoutRequestBodySerializer();
}

class _$CheckoutRequestBodySerializer implements PrimitiveSerializer<CheckoutRequestBody> {
  @override
  final Iterable<Type> types = const [CheckoutRequestBody, _$CheckoutRequestBody];

  @override
  final String wireName = r'CheckoutRequestBody';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CheckoutRequestBody object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.planCode != null) {
      yield r'plan_code';
      yield serializers.serialize(
        object.planCode,
        specifiedType: const FullType(CheckoutRequestBodyPlanCodeEnum),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    CheckoutRequestBody object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required CheckoutRequestBodyBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'plan_code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(CheckoutRequestBodyPlanCodeEnum),
          ) as CheckoutRequestBodyPlanCodeEnum?;
          if (valueDes == null) continue;
          result.planCode = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  CheckoutRequestBody deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CheckoutRequestBodyBuilder();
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


class CheckoutRequestBodyPlanCodeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'studio')
  static const CheckoutRequestBodyPlanCodeEnum studio = _$checkoutRequestBodyPlanCodeEnum_studio;

  static Serializer<CheckoutRequestBodyPlanCodeEnum> get serializer => _$checkoutRequestBodyPlanCodeEnumSerializer;

  const CheckoutRequestBodyPlanCodeEnum._(String name): super(name);

  static BuiltSet<CheckoutRequestBodyPlanCodeEnum> get values => _$checkoutRequestBodyPlanCodeEnumValues;
  static CheckoutRequestBodyPlanCodeEnum valueOf(String name) => _$checkoutRequestBodyPlanCodeEnumValueOf(name);
}

