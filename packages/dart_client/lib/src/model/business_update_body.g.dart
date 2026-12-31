// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'business_update_body.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const BusinessUpdateBodyLanguageDefaultEnum
    _$businessUpdateBodyLanguageDefaultEnum_gu =
    const BusinessUpdateBodyLanguageDefaultEnum._('gu');
const BusinessUpdateBodyLanguageDefaultEnum
    _$businessUpdateBodyLanguageDefaultEnum_hi =
    const BusinessUpdateBodyLanguageDefaultEnum._('hi');
const BusinessUpdateBodyLanguageDefaultEnum
    _$businessUpdateBodyLanguageDefaultEnum_mr =
    const BusinessUpdateBodyLanguageDefaultEnum._('mr');
const BusinessUpdateBodyLanguageDefaultEnum
    _$businessUpdateBodyLanguageDefaultEnum_en =
    const BusinessUpdateBodyLanguageDefaultEnum._('en');

BusinessUpdateBodyLanguageDefaultEnum
    _$businessUpdateBodyLanguageDefaultEnumValueOf(String name) {
  switch (name) {
    case 'gu':
      return _$businessUpdateBodyLanguageDefaultEnum_gu;
    case 'hi':
      return _$businessUpdateBodyLanguageDefaultEnum_hi;
    case 'mr':
      return _$businessUpdateBodyLanguageDefaultEnum_mr;
    case 'en':
      return _$businessUpdateBodyLanguageDefaultEnum_en;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<BusinessUpdateBodyLanguageDefaultEnum>
    _$businessUpdateBodyLanguageDefaultEnumValues = BuiltSet<
        BusinessUpdateBodyLanguageDefaultEnum>(const <BusinessUpdateBodyLanguageDefaultEnum>[
  _$businessUpdateBodyLanguageDefaultEnum_gu,
  _$businessUpdateBodyLanguageDefaultEnum_hi,
  _$businessUpdateBodyLanguageDefaultEnum_mr,
  _$businessUpdateBodyLanguageDefaultEnum_en,
]);

Serializer<BusinessUpdateBodyLanguageDefaultEnum>
    _$businessUpdateBodyLanguageDefaultEnumSerializer =
    _$BusinessUpdateBodyLanguageDefaultEnumSerializer();

class _$BusinessUpdateBodyLanguageDefaultEnumSerializer
    implements PrimitiveSerializer<BusinessUpdateBodyLanguageDefaultEnum> {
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
    BusinessUpdateBodyLanguageDefaultEnum
  ];
  @override
  final String wireName = 'BusinessUpdateBodyLanguageDefaultEnum';

  @override
  Object serialize(
          Serializers serializers, BusinessUpdateBodyLanguageDefaultEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  BusinessUpdateBodyLanguageDefaultEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      BusinessUpdateBodyLanguageDefaultEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$BusinessUpdateBody extends BusinessUpdateBody {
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
  final BusinessUpdateBodyLanguageDefaultEnum? languageDefault;
  @override
  final String? name;
  @override
  final String? phoneE164;
  @override
  final String? pincode;
  @override
  final String? state;

  factory _$BusinessUpdateBody(
          [void Function(BusinessUpdateBodyBuilder)? updates]) =>
      (BusinessUpdateBodyBuilder()..update(updates))._build();

  _$BusinessUpdateBody._(
      {this.addressLine1,
      this.addressLine2,
      this.aiAssistEnabled,
      this.brandTintHex,
      this.category,
      this.city,
      this.country,
      this.description,
      this.languageDefault,
      this.name,
      this.phoneE164,
      this.pincode,
      this.state})
      : super._();
  @override
  BusinessUpdateBody rebuild(
          void Function(BusinessUpdateBodyBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  BusinessUpdateBodyBuilder toBuilder() =>
      BusinessUpdateBodyBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is BusinessUpdateBody &&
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
    return (newBuiltValueToStringHelper(r'BusinessUpdateBody')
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

class BusinessUpdateBodyBuilder
    implements Builder<BusinessUpdateBody, BusinessUpdateBodyBuilder> {
  _$BusinessUpdateBody? _$v;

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

  BusinessUpdateBodyLanguageDefaultEnum? _languageDefault;
  BusinessUpdateBodyLanguageDefaultEnum? get languageDefault =>
      _$this._languageDefault;
  set languageDefault(BusinessUpdateBodyLanguageDefaultEnum? languageDefault) =>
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

  BusinessUpdateBodyBuilder() {
    BusinessUpdateBody._defaults(this);
  }

  BusinessUpdateBodyBuilder get _$this {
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
  void replace(BusinessUpdateBody other) {
    _$v = other as _$BusinessUpdateBody;
  }

  @override
  void update(void Function(BusinessUpdateBodyBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  BusinessUpdateBody build() => _build();

  _$BusinessUpdateBody _build() {
    final _$result = _$v ??
        _$BusinessUpdateBody._(
          addressLine1: addressLine1,
          addressLine2: addressLine2,
          aiAssistEnabled: aiAssistEnabled,
          brandTintHex: brandTintHex,
          category: category,
          city: city,
          country: country,
          description: description,
          languageDefault: languageDefault,
          name: name,
          phoneE164: phoneE164,
          pincode: pincode,
          state: state,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
