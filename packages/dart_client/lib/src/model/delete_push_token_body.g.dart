// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'delete_push_token_body.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$DeletePushTokenBody extends DeletePushTokenBody {
  @override
  final String token;

  factory _$DeletePushTokenBody(
          [void Function(DeletePushTokenBodyBuilder)? updates]) =>
      (DeletePushTokenBodyBuilder()..update(updates))._build();

  _$DeletePushTokenBody._({required this.token}) : super._();
  @override
  DeletePushTokenBody rebuild(
          void Function(DeletePushTokenBodyBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  DeletePushTokenBodyBuilder toBuilder() =>
      DeletePushTokenBodyBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is DeletePushTokenBody && token == other.token;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, token.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'DeletePushTokenBody')
          ..add('token', token))
        .toString();
  }
}

class DeletePushTokenBodyBuilder
    implements Builder<DeletePushTokenBody, DeletePushTokenBodyBuilder> {
  _$DeletePushTokenBody? _$v;

  String? _token;
  String? get token => _$this._token;
  set token(String? token) => _$this._token = token;

  DeletePushTokenBodyBuilder() {
    DeletePushTokenBody._defaults(this);
  }

  DeletePushTokenBodyBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _token = $v.token;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(DeletePushTokenBody other) {
    _$v = other as _$DeletePushTokenBody;
  }

  @override
  void update(void Function(DeletePushTokenBodyBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  DeletePushTokenBody build() => _build();

  _$DeletePushTokenBody _build() {
    final _$result = _$v ??
        _$DeletePushTokenBody._(
          token: BuiltValueNullFieldError.checkNotNull(
              token, r'DeletePushTokenBody', 'token'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
