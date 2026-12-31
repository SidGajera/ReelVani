// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ProfileResponseLanguageEnum _$profileResponseLanguageEnum_gu =
    const ProfileResponseLanguageEnum._('gu');
const ProfileResponseLanguageEnum _$profileResponseLanguageEnum_hi =
    const ProfileResponseLanguageEnum._('hi');
const ProfileResponseLanguageEnum _$profileResponseLanguageEnum_mr =
    const ProfileResponseLanguageEnum._('mr');
const ProfileResponseLanguageEnum _$profileResponseLanguageEnum_en =
    const ProfileResponseLanguageEnum._('en');

ProfileResponseLanguageEnum _$profileResponseLanguageEnumValueOf(String name) {
  switch (name) {
    case 'gu':
      return _$profileResponseLanguageEnum_gu;
    case 'hi':
      return _$profileResponseLanguageEnum_hi;
    case 'mr':
      return _$profileResponseLanguageEnum_mr;
    case 'en':
      return _$profileResponseLanguageEnum_en;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ProfileResponseLanguageEnum>
    _$profileResponseLanguageEnumValues =
    BuiltSet<ProfileResponseLanguageEnum>(const <ProfileResponseLanguageEnum>[
  _$profileResponseLanguageEnum_gu,
  _$profileResponseLanguageEnum_hi,
  _$profileResponseLanguageEnum_mr,
  _$profileResponseLanguageEnum_en,
]);

Serializer<ProfileResponseLanguageEnum>
    _$profileResponseLanguageEnumSerializer =
    _$ProfileResponseLanguageEnumSerializer();

class _$ProfileResponseLanguageEnumSerializer
    implements PrimitiveSerializer<ProfileResponseLanguageEnum> {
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
  final Iterable<Type> types = const <Type>[ProfileResponseLanguageEnum];
  @override
  final String wireName = 'ProfileResponseLanguageEnum';

  @override
  Object serialize(Serializers serializers, ProfileResponseLanguageEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ProfileResponseLanguageEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ProfileResponseLanguageEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$ProfileResponse extends ProfileResponse {
  @override
  final String? email;
  @override
  final bool? emailVerified;
  @override
  final String? firstName;
  @override
  final String id;
  @override
  final ProfileResponseLanguageEnum? language;
  @override
  final String? lastName;
  @override
  final String phoneE164;
  @override
  final bool? phoneVerified;

  factory _$ProfileResponse([void Function(ProfileResponseBuilder)? updates]) =>
      (ProfileResponseBuilder()..update(updates))._build();

  _$ProfileResponse._(
      {this.email,
      this.emailVerified,
      this.firstName,
      required this.id,
      this.language,
      this.lastName,
      required this.phoneE164,
      this.phoneVerified})
      : super._();
  @override
  ProfileResponse rebuild(void Function(ProfileResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ProfileResponseBuilder toBuilder() => ProfileResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ProfileResponse &&
        email == other.email &&
        emailVerified == other.emailVerified &&
        firstName == other.firstName &&
        id == other.id &&
        language == other.language &&
        lastName == other.lastName &&
        phoneE164 == other.phoneE164 &&
        phoneVerified == other.phoneVerified;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, email.hashCode);
    _$hash = $jc(_$hash, emailVerified.hashCode);
    _$hash = $jc(_$hash, firstName.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, language.hashCode);
    _$hash = $jc(_$hash, lastName.hashCode);
    _$hash = $jc(_$hash, phoneE164.hashCode);
    _$hash = $jc(_$hash, phoneVerified.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ProfileResponse')
          ..add('email', email)
          ..add('emailVerified', emailVerified)
          ..add('firstName', firstName)
          ..add('id', id)
          ..add('language', language)
          ..add('lastName', lastName)
          ..add('phoneE164', phoneE164)
          ..add('phoneVerified', phoneVerified))
        .toString();
  }
}

class ProfileResponseBuilder
    implements Builder<ProfileResponse, ProfileResponseBuilder> {
  _$ProfileResponse? _$v;

  String? _email;
  String? get email => _$this._email;
  set email(String? email) => _$this._email = email;

  bool? _emailVerified;
  bool? get emailVerified => _$this._emailVerified;
  set emailVerified(bool? emailVerified) =>
      _$this._emailVerified = emailVerified;

  String? _firstName;
  String? get firstName => _$this._firstName;
  set firstName(String? firstName) => _$this._firstName = firstName;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  ProfileResponseLanguageEnum? _language;
  ProfileResponseLanguageEnum? get language => _$this._language;
  set language(ProfileResponseLanguageEnum? language) =>
      _$this._language = language;

  String? _lastName;
  String? get lastName => _$this._lastName;
  set lastName(String? lastName) => _$this._lastName = lastName;

  String? _phoneE164;
  String? get phoneE164 => _$this._phoneE164;
  set phoneE164(String? phoneE164) => _$this._phoneE164 = phoneE164;

  bool? _phoneVerified;
  bool? get phoneVerified => _$this._phoneVerified;
  set phoneVerified(bool? phoneVerified) =>
      _$this._phoneVerified = phoneVerified;

  ProfileResponseBuilder() {
    ProfileResponse._defaults(this);
  }

  ProfileResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _email = $v.email;
      _emailVerified = $v.emailVerified;
      _firstName = $v.firstName;
      _id = $v.id;
      _language = $v.language;
      _lastName = $v.lastName;
      _phoneE164 = $v.phoneE164;
      _phoneVerified = $v.phoneVerified;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ProfileResponse other) {
    _$v = other as _$ProfileResponse;
  }

  @override
  void update(void Function(ProfileResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ProfileResponse build() => _build();

  _$ProfileResponse _build() {
    final _$result = _$v ??
        _$ProfileResponse._(
          email: email,
          emailVerified: emailVerified,
          firstName: firstName,
          id: BuiltValueNullFieldError.checkNotNull(
              id, r'ProfileResponse', 'id'),
          language: language,
          lastName: lastName,
          phoneE164: BuiltValueNullFieldError.checkNotNull(
              phoneE164, r'ProfileResponse', 'phoneE164'),
          phoneVerified: phoneVerified,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
