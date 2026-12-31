// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_login_body.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AdminLoginBody extends AdminLoginBody {
  @override
  final String email;
  @override
  final String password;
  @override
  final String totpCode;

  factory _$AdminLoginBody([void Function(AdminLoginBodyBuilder)? updates]) =>
      (AdminLoginBodyBuilder()..update(updates))._build();

  _$AdminLoginBody._(
      {required this.email, required this.password, required this.totpCode})
      : super._();
  @override
  AdminLoginBody rebuild(void Function(AdminLoginBodyBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AdminLoginBodyBuilder toBuilder() => AdminLoginBodyBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AdminLoginBody &&
        email == other.email &&
        password == other.password &&
        totpCode == other.totpCode;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, email.hashCode);
    _$hash = $jc(_$hash, password.hashCode);
    _$hash = $jc(_$hash, totpCode.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AdminLoginBody')
          ..add('email', email)
          ..add('password', password)
          ..add('totpCode', totpCode))
        .toString();
  }
}

class AdminLoginBodyBuilder
    implements Builder<AdminLoginBody, AdminLoginBodyBuilder> {
  _$AdminLoginBody? _$v;

  String? _email;
  String? get email => _$this._email;
  set email(String? email) => _$this._email = email;

  String? _password;
  String? get password => _$this._password;
  set password(String? password) => _$this._password = password;

  String? _totpCode;
  String? get totpCode => _$this._totpCode;
  set totpCode(String? totpCode) => _$this._totpCode = totpCode;

  AdminLoginBodyBuilder() {
    AdminLoginBody._defaults(this);
  }

  AdminLoginBodyBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _email = $v.email;
      _password = $v.password;
      _totpCode = $v.totpCode;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AdminLoginBody other) {
    _$v = other as _$AdminLoginBody;
  }

  @override
  void update(void Function(AdminLoginBodyBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AdminLoginBody build() => _build();

  _$AdminLoginBody _build() {
    final _$result = _$v ??
        _$AdminLoginBody._(
          email: BuiltValueNullFieldError.checkNotNull(
              email, r'AdminLoginBody', 'email'),
          password: BuiltValueNullFieldError.checkNotNull(
              password, r'AdminLoginBody', 'password'),
          totpCode: BuiltValueNullFieldError.checkNotNull(
              totpCode, r'AdminLoginBody', 'totpCode'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
