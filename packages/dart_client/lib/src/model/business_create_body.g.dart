// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'business_create_body.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const BusinessCreateBodyLanguageDefaultEnum
    _$businessCreateBodyLanguageDefaultEnum_gu =
    const BusinessCreateBodyLanguageDefaultEnum._('gu');
const BusinessCreateBodyLanguageDefaultEnum
    _$businessCreateBodyLanguageDefaultEnum_hi =
    const BusinessCreateBodyLanguageDefaultEnum._('hi');
const BusinessCreateBodyLanguageDefaultEnum
    _$businessCreateBodyLanguageDefaultEnum_mr =
    const BusinessCreateBodyLanguageDefaultEnum._('mr');
const BusinessCreateBodyLanguageDefaultEnum
    _$businessCreateBodyLanguageDefaultEnum_en =
    const BusinessCreateBodyLanguageDefaultEnum._('en');

BusinessCreateBodyLanguageDefaultEnum
    _$businessCreateBodyLanguageDefaultEnumValueOf(String name) {
  switch (name) {
    case 'gu':
      return _$businessCreateBodyLanguageDefaultEnum_gu;
    case 'hi':
      return _$businessCreateBodyLanguageDefaultEnum_hi;
    case 'mr':
      return _$businessCreateBodyLanguageDefaultEnum_mr;
    case 'en':
      return _$businessCreateBodyLanguageDefaultEnum_en;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<BusinessCreateBodyLanguageDefaultEnum>
    _$businessCreateBodyLanguageDefaultEnumValues = BuiltSet<
        BusinessCreateBodyLanguageDefaultEnum>(const <BusinessCreateBodyLanguageDefaultEnum>[
  _$businessCreateBodyLanguageDefaultEnum_gu,
  _$businessCreateBodyLanguageDefaultEnum_hi,
  _$businessCreateBodyLanguageDefaultEnum_mr,
  _$businessCreateBodyLanguageDefaultEnum_en,
]);

Serializer<BusinessCreateBodyLanguageDefaultEnum>
    _$businessCreateBodyLanguageDefaultEnumSerializer =
    _$BusinessCreateBodyLanguageDefaultEnumSerializer();

class _$BusinessCreateBodyLanguageDefaultEnumSerializer
    implements PrimitiveSerializer<BusinessCreateBodyLanguageDefaultEnum> {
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
  final Iterable<Type> types = const <Type>[
    BusinessCreateBodyLanguageDefaultEnum
  ];
  @override
  final String wireName = 'BusinessCreateBodyLanguageDefaultEnum';

  @override
  Object serialize(
          Serializers serializers, BusinessCreateBodyLanguageDefaultEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  BusinessCreateBodyLanguageDefaultEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      BusinessCreateBodyLanguageDefaultEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$BusinessCreateBody extends BusinessCreateBody {
  @override
  final String? addressLine1;
  @override
  final String? addressLine2;
  @override
  final bool? aiAssistEnabled;
  @override
  final String? brandTintHex;
  @override
  final String? category;
  @override
  final String? city;
  @override
  final String? country;
  @override
  final String? description;
  @override
  final BusinessCreateBodyLanguageDefaultEnum? languageDefault;
  @override
  final String name;
  @override
  final String? phoneE164;
  @override
  final String? pincode;
  @override
  final String? state;

  factory _$BusinessCreateBody(
          [void Function(BusinessCreateBodyBuilder)? updates]) =>
      (BusinessCreateBodyBuilder()..update(updates))._build();

  _$BusinessCreateBody._(
      {this.addressLine1,
      this.addressLine2,
      this.aiAssistEnabled,
      this.brandTintHex,
      this.category,
      this.city,
      this.country,
      this.description,
      this.languageDefault,
      required this.name,
      this.phoneE164,
      this.pincode,
      this.state})
      : super._();
  @override
  BusinessCreateBody rebuild(
          void Function(BusinessCreateBodyBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  BusinessCreateBodyBuilder toBuilder() =>
      BusinessCreateBodyBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is BusinessCreateBody &&
        addressLine1 == other.addressLine1 &&
        addressLine2 == other.addressLine2 &&
        aiAssistEnabled == other.aiAssistEnabled &&
        brandTintHex == other.brandTintHex &&
        category == other.category &&
        city == other.city &&
        country == other.country &&
        description == other.description &&
        languageDefault == other.languageDefault &&
        name == other.name &&
        phoneE164 == other.phoneE164 &&
        pincode == other.pincode &&
        state == other.state;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, addressLine1.hashCode);
    _$hash = $jc(_$hash, addressLine2.hashCode);
    _$hash = $jc(_$hash, aiAssistEnabled.hashCode);
    _$hash = $jc(_$hash, brandTintHex.hashCode);
    _$hash = $jc(_$hash, category.hashCode);
    _$hash = $jc(_$hash, city.hashCode);
    _$hash = $jc(_$hash, country.hashCode);
    _$hash = $jc(_$hash, description.hashCode);
    _$hash = $jc(_$hash, languageDefault.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, phoneE164.hashCode);
    _$hash = $jc(_$hash, pincode.hashCode);
    _$hash = $jc(_$hash, state.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'BusinessCreateBody')
          ..add('addressLine1', addressLine1)
          ..add('addressLine2', addressLine2)
          ..add('aiAssistEnabled', aiAssistEnabled)
          ..add('brandTintHex', brandTintHex)
          ..add('category', category)
          ..add('city', city)
          ..add('country', country)
          ..add('description', description)
          ..add('languageDefault', languageDefault)
          ..add('name', name)
          ..add('phoneE164', phoneE164)
          ..add('pincode', pincode)
          ..add('state', state))
        .toString();
  }
}

class BusinessCreateBodyBuilder
    implements Builder<BusinessCreateBody, BusinessCreateBodyBuilder> {
  _$BusinessCreateBody? _$v;

  String? _addressLine1;
  String? get addressLine1 => _$this._addressLine1;
  set addressLine1(String? addressLine1) => _$this._addressLine1 = addressLine1;

  String? _addressLine2;
  String? get addressLine2 => _$this._addressLine2;
  set addressLine2(String? addressLine2) => _$this._addressLine2 = addressLine2;

  bool? _aiAssistEnabled;
  bool? get aiAssistEnabled => _$this._aiAssistEnabled;
  set aiAssistEnabled(bool? aiAssistEnabled) =>
      _$this._aiAssistEnabled = aiAssistEnabled;

  String? _brandTintHex;
  String? get brandTintHex => _$this._brandTintHex;
  set brandTintHex(String? brandTintHex) => _$this._brandTintHex = brandTintHex;

  String? _category;
  String? get category => _$this._category;
  set category(String? category) => _$this._category = category;

  String? _city;
  String? get city => _$this._city;
  set city(String? city) => _$this._city = city;

  String? _country;
  String? get country => _$this._country;
  set country(String? country) => _$this._country = country;

  String? _description;
  String? get description => _$this._description;
  set description(String? description) => _$this._description = description;

  BusinessCreateBodyLanguageDefaultEnum? _languageDefault;
  BusinessCreateBodyLanguageDefaultEnum? get languageDefault =>
      _$this._languageDefault;
  set languageDefault(BusinessCreateBodyLanguageDefaultEnum? languageDefault) =>
      _$this._languageDefault = languageDefault;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _phoneE164;
  String? get phoneE164 => _$this._phoneE164;
  set phoneE164(String? phoneE164) => _$this._phoneE164 = phoneE164;

  String? _pincode;
  String? get pincode => _$this._pincode;
  set pincode(String? pincode) => _$this._pincode = pincode;

  String? _state;
  String? get state => _$this._state;
  set state(String? state) => _$this._state = state;

  BusinessCreateBodyBuilder() {
    BusinessCreateBody._defaults(this);
  }

  BusinessCreateBodyBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _addressLine1 = $v.addressLine1;
      _addressLine2 = $v.addressLine2;
      _aiAssistEnabled = $v.aiAssistEnabled;
      _brandTintHex = $v.brandTintHex;
      _category = $v.category;
      _city = $v.city;
      _country = $v.country;
      _description = $v.description;
      _languageDefault = $v.languageDefault;
      _name = $v.name;
      _phoneE164 = $v.phoneE164;
      _pincode = $v.pincode;
      _state = $v.state;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(BusinessCreateBody other) {
    _$v = other as _$BusinessCreateBody;
  }

  @override
  void update(void Function(BusinessCreateBodyBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  BusinessCreateBody build() => _build();

  _$BusinessCreateBody _build() {
    final _$result = _$v ??
        _$BusinessCreateBody._(
          addressLine1: addressLine1,
          addressLine2: addressLine2,
          aiAssistEnabled: aiAssistEnabled,
          brandTintHex: brandTintHex,
          category: category,
          city: city,
          country: country,
          description: description,
          languageDefault: languageDefault,
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'BusinessCreateBody', 'name'),
          phoneE164: phoneE164,
          pincode: pincode,
          state: state,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
