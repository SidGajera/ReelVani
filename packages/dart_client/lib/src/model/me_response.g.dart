// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'me_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$MeResponse extends MeResponse {
  @override
  final BuiltList<BusinessSummary>? businesses;
  @override
  final String? email;
  @override
  final String? firstName;
  @override
  final String id;
  @override
  final String language;
  @override
  final DateTime? lastLoginAt;
  @override
  final String? lastName;
  @override
  final String phoneE164;
  @override
  final String status;

  factory _$MeResponse([void Function(MeResponseBuilder)? updates]) =>
      (MeResponseBuilder()..update(updates))._build();

  _$MeResponse._(
      {this.businesses,
      this.email,
      this.firstName,
      required this.id,
      required this.language,
      this.lastLoginAt,
      this.lastName,
      required this.phoneE164,
      required this.status})
      : super._();
  @override
  MeResponse rebuild(void Function(MeResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MeResponseBuilder toBuilder() => MeResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MeResponse &&
        businesses == other.businesses &&
        email == other.email &&
        firstName == other.firstName &&
        id == other.id &&
        language == other.language &&
        lastLoginAt == other.lastLoginAt &&
        lastName == other.lastName &&
        phoneE164 == other.phoneE164 &&
        status == other.status;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, businesses.hashCode);
    _$hash = $jc(_$hash, email.hashCode);
    _$hash = $jc(_$hash, firstName.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, language.hashCode);
    _$hash = $jc(_$hash, lastLoginAt.hashCode);
    _$hash = $jc(_$hash, lastName.hashCode);
    _$hash = $jc(_$hash, phoneE164.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MeResponse')
          ..add('businesses', businesses)
          ..add('email', email)
          ..add('firstName', firstName)
          ..add('id', id)
          ..add('language', language)
          ..add('lastLoginAt', lastLoginAt)
          ..add('lastName', lastName)
          ..add('phoneE164', phoneE164)
          ..add('status', status))
        .toString();
  }
}

class MeResponseBuilder implements Builder<MeResponse, MeResponseBuilder> {
  _$MeResponse? _$v;

  ListBuilder<BusinessSummary>? _businesses;
  ListBuilder<BusinessSummary> get businesses =>
      _$this._businesses ??= ListBuilder<BusinessSummary>();
  set businesses(ListBuilder<BusinessSummary>? businesses) =>
      _$this._businesses = businesses;

  String? _email;
  String? get email => _$this._email;
  set email(String? email) => _$this._email = email;

  String? _firstName;
  String? get firstName => _$this._firstName;
  set firstName(String? firstName) => _$this._firstName = firstName;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _language;
  String? get language => _$this._language;
  set language(String? language) => _$this._language = language;

  DateTime? _lastLoginAt;
  DateTime? get lastLoginAt => _$this._lastLoginAt;
  set lastLoginAt(DateTime? lastLoginAt) => _$this._lastLoginAt = lastLoginAt;

  String? _lastName;
  String? get lastName => _$this._lastName;
  set lastName(String? lastName) => _$this._lastName = lastName;

  String? _phoneE164;
  String? get phoneE164 => _$this._phoneE164;
  set phoneE164(String? phoneE164) => _$this._phoneE164 = phoneE164;

  String? _status;
  String? get status => _$this._status;
  set status(String? status) => _$this._status = status;

  MeResponseBuilder() {
    MeResponse._defaults(this);
  }

  MeResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _businesses = $v.businesses?.toBuilder();
      _email = $v.email;
      _firstName = $v.firstName;
      _id = $v.id;
      _language = $v.language;
      _lastLoginAt = $v.lastLoginAt;
      _lastName = $v.lastName;
      _phoneE164 = $v.phoneE164;
      _status = $v.status;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MeResponse other) {
    _$v = other as _$MeResponse;
  }

  @override
  void update(void Function(MeResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MeResponse build() => _build();

  _$MeResponse _build() {
    _$MeResponse _$result;
    try {
      _$result = _$v ??
          _$MeResponse._(
            businesses: _businesses?.build(),
            email: email,
            firstName: firstName,
            id: BuiltValueNullFieldError.checkNotNull(id, r'MeResponse', 'id'),
            language: BuiltValueNullFieldError.checkNotNull(
                language, r'MeResponse', 'language'),
            lastLoginAt: lastLoginAt,
            lastName: lastName,
            phoneE164: BuiltValueNullFieldError.checkNotNull(
                phoneE164, r'MeResponse', 'phoneE164'),
            status: BuiltValueNullFieldError.checkNotNull(
                status, r'MeResponse', 'status'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'businesses';
        _businesses?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'MeResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
