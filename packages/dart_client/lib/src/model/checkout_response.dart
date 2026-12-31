//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'checkout_response.g.dart';

/// CheckoutResponse
///
/// Properties:
/// * [amountPaise] 
/// * [businessId] 
/// * [currency] 
/// * [hostedCheckout] 
/// * [keyId] 
/// * [orderId] 
/// * [planCode] 
/// * [provider] 
@BuiltValue()
abstract class CheckoutResponse implements Built<CheckoutResponse, CheckoutResponseBuilder> {
  @BuiltValueField(wireName: r'amount_paise')
  int get amountPaise;

  @BuiltValueField(wireName: r'business_id')
  String get businessId;

  @BuiltValueField(wireName: r'currency')
  String get currency;

  @BuiltValueField(wireName: r'hosted_checkout')
  bool? get hostedCheckout;

  @BuiltValueField(wireName: r'key_id')
  String get keyId;

  @BuiltValueField(wireName: r'order_id')
  String get orderId;

  @BuiltValueField(wireName: r'plan_code')
  String get planCode;

  @BuiltValueField(wireName: r'provider')
  String get provider;

  CheckoutResponse._();

  factory CheckoutResponse([void updates(CheckoutResponseBuilder b)]) = _$CheckoutResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CheckoutResponseBuilder b) => b
      ..hostedCheckout = true;

  @BuiltValueSerializer(custom: true)
  static Serializer<CheckoutResponse> get serializer => _$CheckoutResponseSerializer();
}

class _$CheckoutResponseSerializer implements PrimitiveSerializer<CheckoutResponse> {
  @override
  final Iterable<Type> types = const [CheckoutResponse, _$CheckoutResponse];

  @override
  final String wireName = r'CheckoutResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CheckoutResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'amount_paise';
    yield serializers.serialize(
      object.amountPaise,
      specifiedType: const FullType(int),
    );
    yield r'business_id';
    yield serializers.serialize(
      object.businessId,
      specifiedType: const FullType(String),
    );
    yield r'currency';
    yield serializers.serialize(
      object.currency,
      specifiedType: const FullType(String),
    );
    if (object.hostedCheckout != null) {
      yield r'hosted_checkout';
      yield serializers.serialize(
        object.hostedCheckout,
        specifiedType: const FullType(bool),
      );
    }
    yield r'key_id';
    yield serializers.serialize(
      object.keyId,
      specifiedType: const FullType(String),
    );
    yield r'order_id';
    yield serializers.serialize(
      object.orderId,
      specifiedType: const FullType(String),
    );
    yield r'plan_code';
    yield serializers.serialize(
      object.planCode,
      specifiedType: const FullType(String),
    );
    yield r'provider';
    yield serializers.serialize(
      object.provider,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    CheckoutResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required CheckoutResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'amount_paise':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.amountPaise = valueDes;
          break;
        case r'business_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.businessId = valueDes;
          break;
        case r'currency':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.currency = valueDes;
          break;
        case r'hosted_checkout':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.hostedCheckout = valueDes;
          break;
        case r'key_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.keyId = valueDes;
          break;
        case r'order_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.orderId = valueDes;
          break;
        case r'plan_code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.planCode = valueDes;
          break;
        case r'provider':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.provider = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  CheckoutResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CheckoutResponseBuilder();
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


