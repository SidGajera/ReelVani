//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'profile_update_body.g.dart';

/// ProfileUpdateBody
///
/// Properties:
/// * [email] 
/// * [firstName] 
/// * [language] 
/// * [lastName] 
@BuiltValue()
abstract class ProfileUpdateBody implements Built<ProfileUpdateBody, ProfileUpdateBodyBuilder> {
  @BuiltValueField(wireName: r'email')
  String? get email;

  @BuiltValueField(wireName: r'first_name')
  String get firstName;

  @BuiltValueField(wireName: r'language')
  ProfileUpdateBodyLanguageEnum? get language;
  // enum languageEnum {  gu,  hi,  mr,  en,  };

  @BuiltValueField(wireName: r'last_name')
  String? get lastName;

  ProfileUpdateBody._();

  factory ProfileUpdateBody([void updates(ProfileUpdateBodyBuilder b)]) = _$ProfileUpdateBody;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ProfileUpdateBodyBuilder b) => b
      ..lastName = '';

  @BuiltValueSerializer(custom: true)
  static Serializer<ProfileUpdateBody> get serializer => _$ProfileUpdateBodySerializer();
}

class _$ProfileUpdateBodySerializer implements PrimitiveSerializer<ProfileUpdateBody> {
  @override
  final Iterable<Type> types = const [ProfileUpdateBody, _$ProfileUpdateBody];

  @override
  final String wireName = r'ProfileUpdateBody';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ProfileUpdateBody object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.email != null) {
      yield r'email';
      yield serializers.serialize(
        object.email,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'first_name';
    yield serializers.serialize(
      object.firstName,
      specifiedType: const FullType(String),
    );
    if (object.language != null) {
      yield r'language';
      yield serializers.serialize(
        object.language,
        specifiedType: const FullType.nullable(ProfileUpdateBodyLanguageEnum),
      );
    }
    if (object.lastName != null) {
      yield r'last_name';
      yield serializers.serialize(
        object.lastName,
        specifiedType: const FullType(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ProfileUpdateBody object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ProfileUpdateBodyBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'email':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.email = valueDes;
          break;
        case r'first_name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.firstName = valueDes;
          break;
        case r'language':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(ProfileUpdateBodyLanguageEnum),
          ) as ProfileUpdateBodyLanguageEnum?;
          if (valueDes == null) continue;
          result.language = valueDes;
          break;
        case r'last_name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.lastName = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ProfileUpdateBody deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ProfileUpdateBodyBuilder();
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


class ProfileUpdateBodyLanguageEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'gu')
  static const ProfileUpdateBodyLanguageEnum gu = _$profileUpdateBodyLanguageEnum_gu;
  @BuiltValueEnumConst(wireName: r'hi')
  static const ProfileUpdateBodyLanguageEnum hi = _$profileUpdateBodyLanguageEnum_hi;
  @BuiltValueEnumConst(wireName: r'mr')
  static const ProfileUpdateBodyLanguageEnum mr = _$profileUpdateBodyLanguageEnum_mr;
  @BuiltValueEnumConst(wireName: r'en')
  static const ProfileUpdateBodyLanguageEnum en = _$profileUpdateBodyLanguageEnum_en;

  static Serializer<ProfileUpdateBodyLanguageEnum> get serializer => _$profileUpdateBodyLanguageEnumSerializer;

  const ProfileUpdateBodyLanguageEnum._(String name): super(name);

  static BuiltSet<ProfileUpdateBodyLanguageEnum> get values => _$profileUpdateBodyLanguageEnumValues;
  static ProfileUpdateBodyLanguageEnum valueOf(String name) => _$profileUpdateBodyLanguageEnumValueOf(name);
}

