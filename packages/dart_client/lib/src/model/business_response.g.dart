// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'business_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const BusinessResponseLanguageDefaultEnum
    _$businessResponseLanguageDefaultEnum_gu =
    const BusinessResponseLanguageDefaultEnum._('gu');
const BusinessResponseLanguageDefaultEnum
    _$businessResponseLanguageDefaultEnum_hi =
    const BusinessResponseLanguageDefaultEnum._('hi');
const BusinessResponseLanguageDefaultEnum
    _$businessResponseLanguageDefaultEnum_mr =
    const BusinessResponseLanguageDefaultEnum._('mr');
const BusinessResponseLanguageDefaultEnum
    _$businessResponseLanguageDefaultEnum_en =
    const BusinessResponseLanguageDefaultEnum._('en');

BusinessResponseLanguageDefaultEnum
    _$businessResponseLanguageDefaultEnumValueOf(String name) {
  switch (name) {
    case 'gu':
      return _$businessResponseLanguageDefaultEnum_gu;
    case 'hi':
      return _$businessResponseLanguageDefaultEnum_hi;
    case 'mr':
      return _$businessResponseLanguageDefaultEnum_mr;
    case 'en':
      return _$businessResponseLanguageDefaultEnum_en;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<BusinessResponseLanguageDefaultEnum>
    _$businessResponseLanguageDefaultEnumValues = BuiltSet<
        BusinessResponseLanguageDefaultEnum>(const <BusinessResponseLanguageDefaultEnum>[
  _$businessResponseLanguageDefaultEnum_gu,
  _$businessResponseLanguageDefaultEnum_hi,
  _$businessResponseLanguageDefaultEnum_mr,
  _$businessResponseLanguageDefaultEnum_en,
]);

Serializer<BusinessResponseLanguageDefaultEnum>
    _$businessResponseLanguageDefaultEnumSerializer =
    _$BusinessResponseLanguageDefaultEnumSerializer();

class _$BusinessResponseLanguageDefaultEnumSerializer
    implements PrimitiveSerializer<BusinessResponseLanguageDefaultEnum> {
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
    BusinessResponseLanguageDefaultEnum
  ];
  @override
  final String wireName = 'BusinessResponseLanguageDefaultEnum';

  @override
  Object serialize(
          Serializers serializers, BusinessResponseLanguageDefaultEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  BusinessResponseLanguageDefaultEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      BusinessResponseLanguageDefaultEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$BusinessResponse extends BusinessResponse {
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
  final DateTime? createdAt;
  @override
  final String? description;
  @override
  final String id;
  @override
  final BusinessResponseLanguageDefaultEnum? languageDefault;
  @override
  final String? logoAssetId;
  @override
  final String name;
  @override
  final String? phoneE164;
  @override
  final String? pincode;
  @override
  final String? role;
  @override
  final String? state;

  factory _$BusinessResponse(
          [void Function(BusinessResponseBuilder)? updates]) =>
      (BusinessResponseBuilder()..update(updates))._build();

  _$BusinessResponse._(
      {this.addressLine1,
      this.addressLine2,
      this.aiAssistEnabled,
      this.brandTintHex,
      this.category,
      this.city,
      this.country,
      this.createdAt,
      this.description,
      required this.id,
      this.languageDefault,
      this.logoAssetId,
      required this.name,
      this.phoneE164,
      this.pincode,
      this.role,
      this.state})
      : super._();
  @override
  BusinessResponse rebuild(void Function(BusinessResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  BusinessResponseBuilder toBuilder() =>
      BusinessResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is BusinessResponse &&
        addressLine1 == other.addressLine1 &&
        addressLine2 == other.addressLine2 &&
        aiAssistEnabled == other.aiAssistEnabled &&
        brandTintHex == other.brandTintHex &&
        category == other.category &&
        city == other.city &&
        country == other.country &&
        createdAt == other.createdAt &&
        description == other.description &&
        id == other.id &&
        languageDefault == other.languageDefault &&
        logoAssetId == other.logoAssetId &&
        name == other.name &&
        phoneE164 == other.phoneE164 &&
        pincode == other.pincode &&
        role == other.role &&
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
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, description.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, languageDefault.hashCode);
    _$hash = $jc(_$hash, logoAssetId.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, phoneE164.hashCode);
    _$hash = $jc(_$hash, pincode.hashCode);
    _$hash = $jc(_$hash, role.hashCode);
    _$hash = $jc(_$hash, state.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'BusinessResponse')
          ..add('addressLine1', addressLine1)
          ..add('addressLine2', addressLine2)
          ..add('aiAssistEnabled', aiAssistEnabled)
          ..add('brandTintHex', brandTintHex)
          ..add('category', category)
          ..add('city', city)
          ..add('country', country)
          ..add('createdAt', createdAt)
          ..add('description', description)
          ..add('id', id)
          ..add('languageDefault', languageDefault)
          ..add('logoAssetId', logoAssetId)
          ..add('name', name)
          ..add('phoneE164', phoneE164)
          ..add('pincode', pincode)
          ..add('role', role)
          ..add('state', state))
        .toString();
  }
}

class BusinessResponseBuilder
    implements Builder<BusinessResponse, BusinessResponseBuilder> {
  _$BusinessResponse? _$v;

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

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  String? _description;
  String? get description => _$this._description;
  set description(String? description) => _$this._description = description;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  BusinessResponseLanguageDefaultEnum? _languageDefault;
  BusinessResponseLanguageDefaultEnum? get languageDefault =>
      _$this._languageDefault;
  set languageDefault(BusinessResponseLanguageDefaultEnum? languageDefault) =>
      _$this._languageDefault = languageDefault;

  String? _logoAssetId;
  String? get logoAssetId => _$this._logoAssetId;
  set logoAssetId(String? logoAssetId) => _$this._logoAssetId = logoAssetId;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _phoneE164;
  String? get phoneE164 => _$this._phoneE164;
  set phoneE164(String? phoneE164) => _$this._phoneE164 = phoneE164;

  String? _pincode;
  String? get pincode => _$this._pincode;
  set pincode(String? pincode) => _$this._pincode = pincode;

  String? _role;
  String? get role => _$this._role;
  set role(String? role) => _$this._role = role;

  String? _state;
  String? get state => _$this._state;
  set state(String? state) => _$this._state = state;

  BusinessResponseBuilder() {
    BusinessResponse._defaults(this);
  }

  BusinessResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _addressLine1 = $v.addressLine1;
      _addressLine2 = $v.addressLine2;
      _aiAssistEnabled = $v.aiAssistEnabled;
      _brandTintHex = $v.brandTintHex;
      _category = $v.category;
      _city = $v.city;
      _country = $v.country;
      _createdAt = $v.createdAt;
      _description = $v.description;
      _id = $v.id;
      _languageDefault = $v.languageDefault;
      _logoAssetId = $v.logoAssetId;
      _name = $v.name;
      _phoneE164 = $v.phoneE164;
      _pincode = $v.pincode;
      _role = $v.role;
      _state = $v.state;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(BusinessResponse other) {
    _$v = other as _$BusinessResponse;
  }

  @override
  void update(void Function(BusinessResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  BusinessResponse build() => _build();

  _$BusinessResponse _build() {
    final _$result = _$v ??
        _$BusinessResponse._(
          addressLine1: addressLine1,
          addressLine2: addressLine2,
          aiAssistEnabled: aiAssistEnabled,
          brandTintHex: brandTintHex,
          category: category,
          city: city,
          country: country,
          createdAt: createdAt,
          description: description,
          id: BuiltValueNullFieldError.checkNotNull(
              id, r'BusinessResponse', 'id'),
          languageDefault: languageDefault,
          logoAssetId: logoAssetId,
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'BusinessResponse', 'name'),
          phoneE164: phoneE164,
          pincode: pincode,
          role: role,
          state: state,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
