// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_update_body.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ProfileUpdateBodyLanguageEnum _$profileUpdateBodyLanguageEnum_gu =
    const ProfileUpdateBodyLanguageEnum._('gu');
const ProfileUpdateBodyLanguageEnum _$profileUpdateBodyLanguageEnum_hi =
    const ProfileUpdateBodyLanguageEnum._('hi');
const ProfileUpdateBodyLanguageEnum _$profileUpdateBodyLanguageEnum_mr =
    const ProfileUpdateBodyLanguageEnum._('mr');
const ProfileUpdateBodyLanguageEnum _$profileUpdateBodyLanguageEnum_en =
    const ProfileUpdateBodyLanguageEnum._('en');

ProfileUpdateBodyLanguageEnum _$profileUpdateBodyLanguageEnumValueOf(
    String name) {
  switch (name) {
    case 'gu':
      return _$profileUpdateBodyLanguageEnum_gu;
    case 'hi':
      return _$profileUpdateBodyLanguageEnum_hi;
    case 'mr':
      return _$profileUpdateBodyLanguageEnum_mr;
    case 'en':
      return _$profileUpdateBodyLanguageEnum_en;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ProfileUpdateBodyLanguageEnum>
    _$profileUpdateBodyLanguageEnumValues = BuiltSet<
        ProfileUpdateBodyLanguageEnum>(const <ProfileUpdateBodyLanguageEnum>[
  _$profileUpdateBodyLanguageEnum_gu,
  _$profileUpdateBodyLanguageEnum_hi,
  _$profileUpdateBodyLanguageEnum_mr,
  _$profileUpdateBodyLanguageEnum_en,
]);

Serializer<ProfileUpdateBodyLanguageEnum>
    _$profileUpdateBodyLanguageEnumSerializer =
    _$ProfileUpdateBodyLanguageEnumSerializer();

class _$ProfileUpdateBodyLanguageEnumSerializer
    implements PrimitiveSerializer<ProfileUpdateBodyLanguageEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'gu': 'gu',
    'hi': 'hi',
    'mr': 'mr',
    'en': 'en',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'gu': 'gu',
    'hi': 'hi',
    'mr': 'mr',
    'en': 'en',
  };

  @override
  final Iterable<Type> types = const <Type>[ProfileUpdateBodyLanguageEnum];
  @override
  final String wireName = 'ProfileUpdateBodyLanguageEnum';

  @override
  Object serialize(
          Serializers serializers, ProfileUpdateBodyLanguageEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ProfileUpdateBodyLanguageEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ProfileUpdateBodyLanguageEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$ProfileUpdateBody extends ProfileUpdateBody {
  @override
  final String? email;
  @override
  final String firstName;
  @override
  final ProfileUpdateBodyLanguageEnum? language;
  @override
  final String? lastName;

  factory _$ProfileUpdateBody(
          [void Function(ProfileUpdateBodyBuilder)? updates]) =>
      (ProfileUpdateBodyBuilder()..update(updates))._build();

  _$ProfileUpdateBody._(
      {this.email, required this.firstName, this.language, this.lastName})
      : super._();
  @override
  ProfileUpdateBody rebuild(void Function(ProfileUpdateBodyBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ProfileUpdateBodyBuilder toBuilder() =>
      ProfileUpdateBodyBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ProfileUpdateBody &&
        email == other.email &&
        firstName == other.firstName &&
        language == other.language &&
        lastName == other.lastName;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, email.hashCode);
    _$hash = $jc(_$hash, firstName.hashCode);
    _$hash = $jc(_$hash, language.hashCode);
    _$hash = $jc(_$hash, lastName.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ProfileUpdateBody')
          ..add('email', email)
          ..add('firstName', firstName)
          ..add('language', language)
          ..add('lastName', lastName))
        .toString();
  }
}

class ProfileUpdateBodyBuilder
    implements Builder<ProfileUpdateBody, ProfileUpdateBodyBuilder> {
  _$ProfileUpdateBody? _$v;

  String? _email;
  String? get email => _$this._email;
  set email(String? email) => _$this._email = email;

  String? _firstName;
  String? get firstName => _$this._firstName;
  set firstName(String? firstName) => _$this._firstName = firstName;

  ProfileUpdateBodyLanguageEnum? _language;
  ProfileUpdateBodyLanguageEnum? get language => _$this._language;
  set language(ProfileUpdateBodyLanguageEnum? language) =>
      _$this._language = language;

  String? _lastName;
  String? get lastName => _$this._lastName;
  set lastName(String? lastName) => _$this._lastName = lastName;

  ProfileUpdateBodyBuilder() {
    ProfileUpdateBody._defaults(this);
  }

  ProfileUpdateBodyBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _email = $v.email;
      _firstName = $v.firstName;
      _language = $v.language;
      _lastName = $v.lastName;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ProfileUpdateBody other) {
    _$v = other as _$ProfileUpdateBody;
  }

  @override
  void update(void Function(ProfileUpdateBodyBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ProfileUpdateBody build() => _build();

  _$ProfileUpdateBody _build() {
    final _$result = _$v ??
        _$ProfileUpdateBody._(
          email: email,
          firstName: BuiltValueNullFieldError.checkNotNull(
              firstName, r'ProfileUpdateBody', 'firstName'),
          language: language,
          lastName: lastName,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
