// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'waitlist_join_body.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const WaitlistJoinBodyLanguageEnum _$waitlistJoinBodyLanguageEnum_en =
    const WaitlistJoinBodyLanguageEnum._('en');
const WaitlistJoinBodyLanguageEnum _$waitlistJoinBodyLanguageEnum_gu =
    const WaitlistJoinBodyLanguageEnum._('gu');
const WaitlistJoinBodyLanguageEnum _$waitlistJoinBodyLanguageEnum_hi =
    const WaitlistJoinBodyLanguageEnum._('hi');
const WaitlistJoinBodyLanguageEnum _$waitlistJoinBodyLanguageEnum_mr =
    const WaitlistJoinBodyLanguageEnum._('mr');

WaitlistJoinBodyLanguageEnum _$waitlistJoinBodyLanguageEnumValueOf(
    String name) {
  switch (name) {
    case 'en':
      return _$waitlistJoinBodyLanguageEnum_en;
    case 'gu':
      return _$waitlistJoinBodyLanguageEnum_gu;
    case 'hi':
      return _$waitlistJoinBodyLanguageEnum_hi;
    case 'mr':
      return _$waitlistJoinBodyLanguageEnum_mr;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<WaitlistJoinBodyLanguageEnum>
    _$waitlistJoinBodyLanguageEnumValues =
    BuiltSet<WaitlistJoinBodyLanguageEnum>(const <WaitlistJoinBodyLanguageEnum>[
  _$waitlistJoinBodyLanguageEnum_en,
  _$waitlistJoinBodyLanguageEnum_gu,
  _$waitlistJoinBodyLanguageEnum_hi,
  _$waitlistJoinBodyLanguageEnum_mr,
]);

Serializer<WaitlistJoinBodyLanguageEnum>
    _$waitlistJoinBodyLanguageEnumSerializer =
    _$WaitlistJoinBodyLanguageEnumSerializer();

class _$WaitlistJoinBodyLanguageEnumSerializer
    implements PrimitiveSerializer<WaitlistJoinBodyLanguageEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'en': 'en',
    'gu': 'gu',
    'hi': 'hi',
    'mr': 'mr',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'en': 'en',
    'gu': 'gu',
    'hi': 'hi',
    'mr': 'mr',
  };

  @override
  final Iterable<Type> types = const <Type>[WaitlistJoinBodyLanguageEnum];
  @override
  final String wireName = 'WaitlistJoinBodyLanguageEnum';

  @override
  Object serialize(Serializers serializers, WaitlistJoinBodyLanguageEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  WaitlistJoinBodyLanguageEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      WaitlistJoinBodyLanguageEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$WaitlistJoinBody extends WaitlistJoinBody {
  @override
  final String? businessName;
  @override
  final bool consent;
  @override
  final String? consentTextVersion;
  @override
  final WaitlistJoinBodyLanguageEnum? language;
  @override
  final String phoneOrEmail;
  @override
  final String? sourcePath;
  @override
  final String? website;

  factory _$WaitlistJoinBody(
          [void Function(WaitlistJoinBodyBuilder)? updates]) =>
      (WaitlistJoinBodyBuilder()..update(updates))._build();

  _$WaitlistJoinBody._(
      {this.businessName,
      required this.consent,
      this.consentTextVersion,
      this.language,
      required this.phoneOrEmail,
      this.sourcePath,
      this.website})
      : super._();
  @override
  WaitlistJoinBody rebuild(void Function(WaitlistJoinBodyBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  WaitlistJoinBodyBuilder toBuilder() =>
      WaitlistJoinBodyBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is WaitlistJoinBody &&
        businessName == other.businessName &&
        consent == other.consent &&
        consentTextVersion == other.consentTextVersion &&
        language == other.language &&
        phoneOrEmail == other.phoneOrEmail &&
        sourcePath == other.sourcePath &&
        website == other.website;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, businessName.hashCode);
    _$hash = $jc(_$hash, consent.hashCode);
    _$hash = $jc(_$hash, consentTextVersion.hashCode);
    _$hash = $jc(_$hash, language.hashCode);
    _$hash = $jc(_$hash, phoneOrEmail.hashCode);
    _$hash = $jc(_$hash, sourcePath.hashCode);
    _$hash = $jc(_$hash, website.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'WaitlistJoinBody')
          ..add('businessName', businessName)
          ..add('consent', consent)
          ..add('consentTextVersion', consentTextVersion)
          ..add('language', language)
          ..add('phoneOrEmail', phoneOrEmail)
          ..add('sourcePath', sourcePath)
          ..add('website', website))
        .toString();
  }
}

class WaitlistJoinBodyBuilder
    implements Builder<WaitlistJoinBody, WaitlistJoinBodyBuilder> {
  _$WaitlistJoinBody? _$v;

  String? _businessName;
  String? get businessName => _$this._businessName;
  set businessName(String? businessName) => _$this._businessName = businessName;

  bool? _consent;
  bool? get consent => _$this._consent;
  set consent(bool? consent) => _$this._consent = consent;

  String? _consentTextVersion;
  String? get consentTextVersion => _$this._consentTextVersion;
  set consentTextVersion(String? consentTextVersion) =>
      _$this._consentTextVersion = consentTextVersion;

  WaitlistJoinBodyLanguageEnum? _language;
  WaitlistJoinBodyLanguageEnum? get language => _$this._language;
  set language(WaitlistJoinBodyLanguageEnum? language) =>
      _$this._language = language;

  String? _phoneOrEmail;
  String? get phoneOrEmail => _$this._phoneOrEmail;
  set phoneOrEmail(String? phoneOrEmail) => _$this._phoneOrEmail = phoneOrEmail;

  String? _sourcePath;
  String? get sourcePath => _$this._sourcePath;
  set sourcePath(String? sourcePath) => _$this._sourcePath = sourcePath;

  String? _website;
  String? get website => _$this._website;
  set website(String? website) => _$this._website = website;

  WaitlistJoinBodyBuilder() {
    WaitlistJoinBody._defaults(this);
  }

  WaitlistJoinBodyBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _businessName = $v.businessName;
      _consent = $v.consent;
      _consentTextVersion = $v.consentTextVersion;
      _language = $v.language;
      _phoneOrEmail = $v.phoneOrEmail;
      _sourcePath = $v.sourcePath;
      _website = $v.website;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(WaitlistJoinBody other) {
    _$v = other as _$WaitlistJoinBody;
  }

  @override
  void update(void Function(WaitlistJoinBodyBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  WaitlistJoinBody build() => _build();

  _$WaitlistJoinBody _build() {
    final _$result = _$v ??
        _$WaitlistJoinBody._(
          businessName: businessName,
          consent: BuiltValueNullFieldError.checkNotNull(
              consent, r'WaitlistJoinBody', 'consent'),
          consentTextVersion: consentTextVersion,
          language: language,
          phoneOrEmail: BuiltValueNullFieldError.checkNotNull(
              phoneOrEmail, r'WaitlistJoinBody', 'phoneOrEmail'),
          sourcePath: sourcePath,
          website: website,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
