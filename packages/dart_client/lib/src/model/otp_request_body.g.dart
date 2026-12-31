// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'otp_request_body.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$OtpRequestBody extends OtpRequestBody {
  @override
  final String phoneE164;

  factory _$OtpRequestBody([void Function(OtpRequestBodyBuilder)? updates]) =>
      (OtpRequestBodyBuilder()..update(updates))._build();

  _$OtpRequestBody._({required this.phoneE164}) : super._();
  @override
  OtpRequestBody rebuild(void Function(OtpRequestBodyBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  OtpRequestBodyBuilder toBuilder() => OtpRequestBodyBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is OtpRequestBody && phoneE164 == other.phoneE164;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, phoneE164.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'OtpRequestBody')
          ..add('phoneE164', phoneE164))
        .toString();
  }
}

class OtpRequestBodyBuilder
    implements Builder<OtpRequestBody, OtpRequestBodyBuilder> {
  _$OtpRequestBody? _$v;

  String? _phoneE164;
  String? get phoneE164 => _$this._phoneE164;
  set phoneE164(String? phoneE164) => _$this._phoneE164 = phoneE164;

  OtpRequestBodyBuilder() {
    OtpRequestBody._defaults(this);
  }

  OtpRequestBodyBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _phoneE164 = $v.phoneE164;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(OtpRequestBody other) {
    _$v = other as _$OtpRequestBody;
  }

  @override
  void update(void Function(OtpRequestBodyBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  OtpRequestBody build() => _build();

  _$OtpRequestBody _build() {
    final _$result = _$v ??
        _$OtpRequestBody._(
          phoneE164: BuiltValueNullFieldError.checkNotNull(
              phoneE164, r'OtpRequestBody', 'phoneE164'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
