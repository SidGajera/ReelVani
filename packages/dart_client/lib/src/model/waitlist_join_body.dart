//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'waitlist_join_body.g.dart';

/// WaitlistJoinBody
///
/// Properties:
/// * [businessName] 
/// * [consent] 
/// * [consentTextVersion] 
/// * [language] 
/// * [phoneOrEmail] 
/// * [sourcePath] 
/// * [website] 
@BuiltValue()
abstract class WaitlistJoinBody implements Built<WaitlistJoinBody, WaitlistJoinBodyBuilder> {
  @BuiltValueField(wireName: r'business_name')
  String? get businessName;

  @BuiltValueField(wireName: r'consent')
  bool get consent;

  @BuiltValueField(wireName: r'consent_text_version')
  String? get consentTextVersion;

  @BuiltValueField(wireName: r'language')
  WaitlistJoinBodyLanguageEnum? get language;
  // enum languageEnum {  en,  gu,  hi,  mr,  };

  @BuiltValueField(wireName: r'phone_or_email')
  String get phoneOrEmail;

  @BuiltValueField(wireName: r'source_path')
  String? get sourcePath;

  @BuiltValueField(wireName: r'website')
  String? get website;

  WaitlistJoinBody._();

  factory WaitlistJoinBody([void updates(WaitlistJoinBodyBuilder b)]) = _$WaitlistJoinBody;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(WaitlistJoinBodyBuilder b) => b
      ..consentTextVersion = 'v1'
      ..language = WaitlistJoinBodyLanguageEnum.valueOf('en')
      ..website = '';

  @BuiltValueSerializer(custom: true)
  static Serializer<WaitlistJoinBody> get serializer => _$WaitlistJoinBodySerializer();
}

class _$WaitlistJoinBodySerializer implements PrimitiveSerializer<WaitlistJoinBody> {
  @override
  final Iterable<Type> types = const [WaitlistJoinBody, _$WaitlistJoinBody];

  @override
  final String wireName = r'WaitlistJoinBody';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    WaitlistJoinBody object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.businessName != null) {
      yield r'business_name';
      yield serializers.serialize(
        object.businessName,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'consent';
    yield serializers.serialize(
      object.consent,
      specifiedType: const FullType(bool),
    );
    if (object.consentTextVersion != null) {
      yield r'consent_text_version';
      yield serializers.serialize(
        object.consentTextVersion,
        specifiedType: const FullType(String),
      );
    }
    if (object.language != null) {
      yield r'language';
      yield serializers.serialize(
        object.language,
        specifiedType: const FullType(WaitlistJoinBodyLanguageEnum),
      );
    }
    yield r'phone_or_email';
    yield serializers.serialize(
      object.phoneOrEmail,
      specifiedType: const FullType(String),
    );
    if (object.sourcePath != null) {
      yield r'source_path';
      yield serializers.serialize(
        object.sourcePath,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.website != null) {
      yield r'website';
      yield serializers.serialize(
        object.website,
        specifiedType: const FullType(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    WaitlistJoinBody object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required WaitlistJoinBodyBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'business_name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.businessName = valueDes;
          break;
        case r'consent':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.consent = valueDes;
          break;
        case r'consent_text_version':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.consentTextVersion = valueDes;
          break;
        case r'language':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(WaitlistJoinBodyLanguageEnum),
          ) as WaitlistJoinBodyLanguageEnum?;
          if (valueDes == null) continue;
          result.language = valueDes;
          break;
        case r'phone_or_email':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.phoneOrEmail = valueDes;
          break;
        case r'source_path':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.sourcePath = valueDes;
          break;
        case r'website':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.website = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  WaitlistJoinBody deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = WaitlistJoinBodyBuilder();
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


class WaitlistJoinBodyLanguageEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'en')
  static const WaitlistJoinBodyLanguageEnum en = _$waitlistJoinBodyLanguageEnum_en;
  @BuiltValueEnumConst(wireName: r'gu')
  static const WaitlistJoinBodyLanguageEnum gu = _$waitlistJoinBodyLanguageEnum_gu;
  @BuiltValueEnumConst(wireName: r'hi')
  static const WaitlistJoinBodyLanguageEnum hi = _$waitlistJoinBodyLanguageEnum_hi;
  @BuiltValueEnumConst(wireName: r'mr')
  static const WaitlistJoinBodyLanguageEnum mr = _$waitlistJoinBodyLanguageEnum_mr;

  static Serializer<WaitlistJoinBodyLanguageEnum> get serializer => _$waitlistJoinBodyLanguageEnumSerializer;

  const WaitlistJoinBodyLanguageEnum._(String name): super(name);

  static BuiltSet<WaitlistJoinBodyLanguageEnum> get values => _$waitlistJoinBodyLanguageEnumValues;
  static WaitlistJoinBodyLanguageEnum valueOf(String name) => _$waitlistJoinBodyLanguageEnumValueOf(name);
}

