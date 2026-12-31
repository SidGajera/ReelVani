//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'business_update_body.g.dart';

/// BusinessUpdateBody
///
/// Properties:
/// * [addressLine1] 
/// * [addressLine2] 
/// * [aiAssistEnabled] 
/// * [brandTintHex] 
/// * [category] 
/// * [city] 
/// * [country] 
/// * [description] 
/// * [languageDefault] 
/// * [name] 
/// * [phoneE164] 
/// * [pincode] 
/// * [state] 
@BuiltValue()
abstract class BusinessUpdateBody implements Built<BusinessUpdateBody, BusinessUpdateBodyBuilder> {
  @BuiltValueField(wireName: r'address_line1')
  String? get addressLine1;

  @BuiltValueField(wireName: r'address_line2')
  String? get addressLine2;

  @BuiltValueField(wireName: r'ai_assist_enabled')
  bool? get aiAssistEnabled;

  @BuiltValueField(wireName: r'brand_tint_hex')
  String? get brandTintHex;

  @BuiltValueField(wireName: r'category')
  String? get category;

  @BuiltValueField(wireName: r'city')
  String? get city;

  @BuiltValueField(wireName: r'country')
  String? get country;

  @BuiltValueField(wireName: r'description')
  String? get description;

  @BuiltValueField(wireName: r'language_default')
  BusinessUpdateBodyLanguageDefaultEnum? get languageDefault;
  // enum languageDefaultEnum {  gu,  hi,  mr,  en,  };

  @BuiltValueField(wireName: r'name')
  String? get name;

  @BuiltValueField(wireName: r'phone_e164')
  String? get phoneE164;

  @BuiltValueField(wireName: r'pincode')
  String? get pincode;

  @BuiltValueField(wireName: r'state')
  String? get state;

  BusinessUpdateBody._();

  factory BusinessUpdateBody([void updates(BusinessUpdateBodyBuilder b)]) = _$BusinessUpdateBody;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(BusinessUpdateBodyBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<BusinessUpdateBody> get serializer => _$BusinessUpdateBodySerializer();
}

class _$BusinessUpdateBodySerializer implements PrimitiveSerializer<BusinessUpdateBody> {
  @override
  final Iterable<Type> types = const [BusinessUpdateBody, _$BusinessUpdateBody];

  @override
  final String wireName = r'BusinessUpdateBody';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    BusinessUpdateBody object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.addressLine1 != null) {
      yield r'address_line1';
      yield serializers.serialize(
        object.addressLine1,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.addressLine2 != null) {
      yield r'address_line2';
      yield serializers.serialize(
        object.addressLine2,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.aiAssistEnabled != null) {
      yield r'ai_assist_enabled';
      yield serializers.serialize(
        object.aiAssistEnabled,
        specifiedType: const FullType.nullable(bool),
      );
    }
    if (object.brandTintHex != null) {
      yield r'brand_tint_hex';
      yield serializers.serialize(
        object.brandTintHex,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.category != null) {
      yield r'category';
      yield serializers.serialize(
        object.category,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.city != null) {
      yield r'city';
      yield serializers.serialize(
        object.city,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.country != null) {
      yield r'country';
      yield serializers.serialize(
        object.country,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.description != null) {
      yield r'description';
      yield serializers.serialize(
        object.description,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.languageDefault != null) {
      yield r'language_default';
      yield serializers.serialize(
        object.languageDefault,
        specifiedType: const FullType.nullable(BusinessUpdateBodyLanguageDefaultEnum),
      );
    }
    if (object.name != null) {
      yield r'name';
      yield serializers.serialize(
        object.name,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.phoneE164 != null) {
      yield r'phone_e164';
      yield serializers.serialize(
        object.phoneE164,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.pincode != null) {
      yield r'pincode';
      yield serializers.serialize(
        object.pincode,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.state != null) {
      yield r'state';
      yield serializers.serialize(
        object.state,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    BusinessUpdateBody object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required BusinessUpdateBodyBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'address_line1':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.addressLine1 = valueDes;
          break;
        case r'address_line2':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.addressLine2 = valueDes;
          break;
        case r'ai_assist_enabled':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.aiAssistEnabled = valueDes;
          break;
        case r'brand_tint_hex':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.brandTintHex = valueDes;
          break;
        case r'category':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.category = valueDes;
          break;
        case r'city':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.city = valueDes;
          break;
        case r'country':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.country = valueDes;
          break;
        case r'description':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.description = valueDes;
          break;
        case r'language_default':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BusinessUpdateBodyLanguageDefaultEnum),
          ) as BusinessUpdateBodyLanguageDefaultEnum?;
          if (valueDes == null) continue;
          result.languageDefault = valueDes;
          break;
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.name = valueDes;
          break;
        case r'phone_e164':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.phoneE164 = valueDes;
          break;
        case r'pincode':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.pincode = valueDes;
          break;
        case r'state':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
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
  BusinessUpdateBody deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = BusinessUpdateBodyBuilder();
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


class BusinessUpdateBodyLanguageDefaultEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'gu')
  static const BusinessUpdateBodyLanguageDefaultEnum gu = _$businessUpdateBodyLanguageDefaultEnum_gu;
  @BuiltValueEnumConst(wireName: r'hi')
  static const BusinessUpdateBodyLanguageDefaultEnum hi = _$businessUpdateBodyLanguageDefaultEnum_hi;
  @BuiltValueEnumConst(wireName: r'mr')
  static const BusinessUpdateBodyLanguageDefaultEnum mr = _$businessUpdateBodyLanguageDefaultEnum_mr;
  @BuiltValueEnumConst(wireName: r'en')
  static const BusinessUpdateBodyLanguageDefaultEnum en = _$businessUpdateBodyLanguageDefaultEnum_en;

  static Serializer<BusinessUpdateBodyLanguageDefaultEnum> get serializer => _$businessUpdateBodyLanguageDefaultEnumSerializer;

  const BusinessUpdateBodyLanguageDefaultEnum._(String name): super(name);

  static BuiltSet<BusinessUpdateBodyLanguageDefaultEnum> get values => _$businessUpdateBodyLanguageDefaultEnumValues;
  static BusinessUpdateBodyLanguageDefaultEnum valueOf(String name) => _$businessUpdateBodyLanguageDefaultEnumValueOf(name);
}

