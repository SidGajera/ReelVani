// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'checkout_request_body.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const CheckoutRequestBodyPlanCodeEnum _$checkoutRequestBodyPlanCodeEnum_studio =
    const CheckoutRequestBodyPlanCodeEnum._('studio');

CheckoutRequestBodyPlanCodeEnum _$checkoutRequestBodyPlanCodeEnumValueOf(
    String name) {
  switch (name) {
    case 'studio':
      return _$checkoutRequestBodyPlanCodeEnum_studio;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<CheckoutRequestBodyPlanCodeEnum>
    _$checkoutRequestBodyPlanCodeEnumValues = BuiltSet<
        CheckoutRequestBodyPlanCodeEnum>(const <CheckoutRequestBodyPlanCodeEnum>[
  _$checkoutRequestBodyPlanCodeEnum_studio,
]);

Serializer<CheckoutRequestBodyPlanCodeEnum>
    _$checkoutRequestBodyPlanCodeEnumSerializer =
    _$CheckoutRequestBodyPlanCodeEnumSerializer();

class _$CheckoutRequestBodyPlanCodeEnumSerializer
    implements PrimitiveSerializer<CheckoutRequestBodyPlanCodeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'studio': 'studio',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'studio': 'studio',
  };

  @override
  final Iterable<Type> types = const <Type>[CheckoutRequestBodyPlanCodeEnum];
  @override
  final String wireName = 'CheckoutRequestBodyPlanCodeEnum';

  @override
  Object serialize(
          Serializers serializers, CheckoutRequestBodyPlanCodeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  CheckoutRequestBodyPlanCodeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      CheckoutRequestBodyPlanCodeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$CheckoutRequestBody extends CheckoutRequestBody {
  @override
  final CheckoutRequestBodyPlanCodeEnum? planCode;

  factory _$CheckoutRequestBody(
          [void Function(CheckoutRequestBodyBuilder)? updates]) =>
      (CheckoutRequestBodyBuilder()..update(updates))._build();

  _$CheckoutRequestBody._({this.planCode}) : super._();
  @override
  CheckoutRequestBody rebuild(
          void Function(CheckoutRequestBodyBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CheckoutRequestBodyBuilder toBuilder() =>
      CheckoutRequestBodyBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CheckoutRequestBody && planCode == other.planCode;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, planCode.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'CheckoutRequestBody')
          ..add('planCode', planCode))
        .toString();
  }
}

class CheckoutRequestBodyBuilder
    implements Builder<CheckoutRequestBody, CheckoutRequestBodyBuilder> {
  _$CheckoutRequestBody? _$v;

  CheckoutRequestBodyPlanCodeEnum? _planCode;
  CheckoutRequestBodyPlanCodeEnum? get planCode => _$this._planCode;
  set planCode(CheckoutRequestBodyPlanCodeEnum? planCode) =>
      _$this._planCode = planCode;

  CheckoutRequestBodyBuilder() {
    CheckoutRequestBody._defaults(this);
  }

  CheckoutRequestBodyBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _planCode = $v.planCode;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CheckoutRequestBody other) {
    _$v = other as _$CheckoutRequestBody;
  }

  @override
  void update(void Function(CheckoutRequestBodyBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CheckoutRequestBody build() => _build();

  _$CheckoutRequestBody _build() {
    final _$result = _$v ??
        _$CheckoutRequestBody._(
          planCode: planCode,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
