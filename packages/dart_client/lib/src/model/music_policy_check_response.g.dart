// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'music_policy_check_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$MusicPolicyCheckResponse extends MusicPolicyCheckResponse {
  @override
  final bool allowed;
  @override
  final String code;
  @override
  final String message;
  @override
  final String result;

  factory _$MusicPolicyCheckResponse(
          [void Function(MusicPolicyCheckResponseBuilder)? updates]) =>
      (MusicPolicyCheckResponseBuilder()..update(updates))._build();

  _$MusicPolicyCheckResponse._(
      {required this.allowed,
      required this.code,
      required this.message,
      required this.result})
      : super._();
  @override
  MusicPolicyCheckResponse rebuild(
          void Function(MusicPolicyCheckResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MusicPolicyCheckResponseBuilder toBuilder() =>
      MusicPolicyCheckResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MusicPolicyCheckResponse &&
        allowed == other.allowed &&
        code == other.code &&
        message == other.message &&
        result == other.result;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, allowed.hashCode);
    _$hash = $jc(_$hash, code.hashCode);
    _$hash = $jc(_$hash, message.hashCode);
    _$hash = $jc(_$hash, result.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MusicPolicyCheckResponse')
          ..add('allowed', allowed)
          ..add('code', code)
          ..add('message', message)
          ..add('result', result))
        .toString();
  }
}

class MusicPolicyCheckResponseBuilder
    implements
        Builder<MusicPolicyCheckResponse, MusicPolicyCheckResponseBuilder> {
  _$MusicPolicyCheckResponse? _$v;

  bool? _allowed;
  bool? get allowed => _$this._allowed;
  set allowed(bool? allowed) => _$this._allowed = allowed;

  String? _code;
  String? get code => _$this._code;
  set code(String? code) => _$this._code = code;

  String? _message;
  String? get message => _$this._message;
  set message(String? message) => _$this._message = message;

  String? _result;
  String? get result => _$this._result;
  set result(String? result) => _$this._result = result;

  MusicPolicyCheckResponseBuilder() {
    MusicPolicyCheckResponse._defaults(this);
  }

  MusicPolicyCheckResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _allowed = $v.allowed;
      _code = $v.code;
      _message = $v.message;
      _result = $v.result;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MusicPolicyCheckResponse other) {
    _$v = other as _$MusicPolicyCheckResponse;
  }

  @override
  void update(void Function(MusicPolicyCheckResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MusicPolicyCheckResponse build() => _build();

  _$MusicPolicyCheckResponse _build() {
    final _$result = _$v ??
        _$MusicPolicyCheckResponse._(
          allowed: BuiltValueNullFieldError.checkNotNull(
              allowed, r'MusicPolicyCheckResponse', 'allowed'),
          code: BuiltValueNullFieldError.checkNotNull(
              code, r'MusicPolicyCheckResponse', 'code'),
          message: BuiltValueNullFieldError.checkNotNull(
              message, r'MusicPolicyCheckResponse', 'message'),
          result: BuiltValueNullFieldError.checkNotNull(
              result, r'MusicPolicyCheckResponse', 'result'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
