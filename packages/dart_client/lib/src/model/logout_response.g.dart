// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'logout_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const LogoutResponseStatusEnum _$logoutResponseStatusEnum_loggedOut =
    const LogoutResponseStatusEnum._('loggedOut');

LogoutResponseStatusEnum _$logoutResponseStatusEnumValueOf(String name) {
  switch (name) {
    case 'loggedOut':
      return _$logoutResponseStatusEnum_loggedOut;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<LogoutResponseStatusEnum> _$logoutResponseStatusEnumValues =
    BuiltSet<LogoutResponseStatusEnum>(const <LogoutResponseStatusEnum>[
  _$logoutResponseStatusEnum_loggedOut,
]);

Serializer<LogoutResponseStatusEnum> _$logoutResponseStatusEnumSerializer =
    _$LogoutResponseStatusEnumSerializer();

class _$LogoutResponseStatusEnumSerializer
    implements PrimitiveSerializer<LogoutResponseStatusEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'loggedOut': 'logged_out',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'logged_out': 'loggedOut',
  };

  @override
  final Iterable<Type> types = const <Type>[LogoutResponseStatusEnum];
  @override
  final String wireName = 'LogoutResponseStatusEnum';

  @override
  Object serialize(Serializers serializers, LogoutResponseStatusEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  LogoutResponseStatusEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      LogoutResponseStatusEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$LogoutResponse extends LogoutResponse {
  @override
  final LogoutResponseStatusEnum? status;

  factory _$LogoutResponse([void Function(LogoutResponseBuilder)? updates]) =>
      (LogoutResponseBuilder()..update(updates))._build();

  _$LogoutResponse._({this.status}) : super._();
  @override
  LogoutResponse rebuild(void Function(LogoutResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  LogoutResponseBuilder toBuilder() => LogoutResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is LogoutResponse && status == other.status;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'LogoutResponse')
          ..add('status', status))
        .toString();
  }
}

class LogoutResponseBuilder
    implements Builder<LogoutResponse, LogoutResponseBuilder> {
  _$LogoutResponse? _$v;

  LogoutResponseStatusEnum? _status;
  LogoutResponseStatusEnum? get status => _$this._status;
  set status(LogoutResponseStatusEnum? status) => _$this._status = status;

  LogoutResponseBuilder() {
    LogoutResponse._defaults(this);
  }

  LogoutResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _status = $v.status;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(LogoutResponse other) {
    _$v = other as _$LogoutResponse;
  }

  @override
  void update(void Function(LogoutResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  LogoutResponse build() => _build();

  _$LogoutResponse _build() {
    final _$result = _$v ??
        _$LogoutResponse._(
          status: status,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
