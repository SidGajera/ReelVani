// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'checkout_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CheckoutResponse extends CheckoutResponse {
  @override
  final int amountPaise;
  @override
  final String businessId;
  @override
  final String currency;
  @override
  final bool? hostedCheckout;
  @override
  final String keyId;
  @override
  final String orderId;
  @override
  final String planCode;
  @override
  final String provider;

  factory _$CheckoutResponse(
          [void Function(CheckoutResponseBuilder)? updates]) =>
      (CheckoutResponseBuilder()..update(updates))._build();

  _$CheckoutResponse._(
      {required this.amountPaise,
      required this.businessId,
      required this.currency,
      this.hostedCheckout,
      required this.keyId,
      required this.orderId,
      required this.planCode,
      required this.provider})
      : super._();
  @override
  CheckoutResponse rebuild(void Function(CheckoutResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CheckoutResponseBuilder toBuilder() =>
      CheckoutResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CheckoutResponse &&
        amountPaise == other.amountPaise &&
        businessId == other.businessId &&
        currency == other.currency &&
        hostedCheckout == other.hostedCheckout &&
        keyId == other.keyId &&
        orderId == other.orderId &&
        planCode == other.planCode &&
        provider == other.provider;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, amountPaise.hashCode);
    _$hash = $jc(_$hash, businessId.hashCode);
    _$hash = $jc(_$hash, currency.hashCode);
    _$hash = $jc(_$hash, hostedCheckout.hashCode);
    _$hash = $jc(_$hash, keyId.hashCode);
    _$hash = $jc(_$hash, orderId.hashCode);
    _$hash = $jc(_$hash, planCode.hashCode);
    _$hash = $jc(_$hash, provider.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'CheckoutResponse')
          ..add('amountPaise', amountPaise)
          ..add('businessId', businessId)
          ..add('currency', currency)
          ..add('hostedCheckout', hostedCheckout)
          ..add('keyId', keyId)
          ..add('orderId', orderId)
          ..add('planCode', planCode)
          ..add('provider', provider))
        .toString();
  }
}

class CheckoutResponseBuilder
    implements Builder<CheckoutResponse, CheckoutResponseBuilder> {
  _$CheckoutResponse? _$v;

  int? _amountPaise;
  int? get amountPaise => _$this._amountPaise;
  set amountPaise(int? amountPaise) => _$this._amountPaise = amountPaise;

  String? _businessId;
  String? get businessId => _$this._businessId;
  set businessId(String? businessId) => _$this._businessId = businessId;

  String? _currency;
  String? get currency => _$this._currency;
  set currency(String? currency) => _$this._currency = currency;

  bool? _hostedCheckout;
  bool? get hostedCheckout => _$this._hostedCheckout;
  set hostedCheckout(bool? hostedCheckout) =>
      _$this._hostedCheckout = hostedCheckout;

  String? _keyId;
  String? get keyId => _$this._keyId;
  set keyId(String? keyId) => _$this._keyId = keyId;

  String? _orderId;
  String? get orderId => _$this._orderId;
  set orderId(String? orderId) => _$this._orderId = orderId;

  String? _planCode;
  String? get planCode => _$this._planCode;
  set planCode(String? planCode) => _$this._planCode = planCode;

  String? _provider;
  String? get provider => _$this._provider;
  set provider(String? provider) => _$this._provider = provider;

  CheckoutResponseBuilder() {
    CheckoutResponse._defaults(this);
  }

  CheckoutResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _amountPaise = $v.amountPaise;
      _businessId = $v.businessId;
      _currency = $v.currency;
      _hostedCheckout = $v.hostedCheckout;
      _keyId = $v.keyId;
      _orderId = $v.orderId;
      _planCode = $v.planCode;
      _provider = $v.provider;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CheckoutResponse other) {
    _$v = other as _$CheckoutResponse;
  }

  @override
  void update(void Function(CheckoutResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CheckoutResponse build() => _build();

  _$CheckoutResponse _build() {
    final _$result = _$v ??
        _$CheckoutResponse._(
          amountPaise: BuiltValueNullFieldError.checkNotNull(
              amountPaise, r'CheckoutResponse', 'amountPaise'),
          businessId: BuiltValueNullFieldError.checkNotNull(
              businessId, r'CheckoutResponse', 'businessId'),
          currency: BuiltValueNullFieldError.checkNotNull(
              currency, r'CheckoutResponse', 'currency'),
          hostedCheckout: hostedCheckout,
          keyId: BuiltValueNullFieldError.checkNotNull(
              keyId, r'CheckoutResponse', 'keyId'),
          orderId: BuiltValueNullFieldError.checkNotNull(
              orderId, r'CheckoutResponse', 'orderId'),
          planCode: BuiltValueNullFieldError.checkNotNull(
              planCode, r'CheckoutResponse', 'planCode'),
          provider: BuiltValueNullFieldError.checkNotNull(
              provider, r'CheckoutResponse', 'provider'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
