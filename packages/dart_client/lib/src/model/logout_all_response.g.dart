// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'logout_all_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const LogoutAllResponseStatusEnum _$logoutAllResponseStatusEnum_loggedOutAll =
    const LogoutAllResponseStatusEnum._('loggedOutAll');

LogoutAllResponseStatusEnum _$logoutAllResponseStatusEnumValueOf(String name) {
  switch (name) {
    case 'loggedOutAll':
      return _$logoutAllResponseStatusEnum_loggedOutAll;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<LogoutAllResponseStatusEnum>
    _$logoutAllResponseStatusEnumValues =
    BuiltSet<LogoutAllResponseStatusEnum>(const <LogoutAllResponseStatusEnum>[
  _$logoutAllResponseStatusEnum_loggedOutAll,
]);

Serializer<LogoutAllResponseStatusEnum>
    _$logoutAllResponseStatusEnumSerializer =
    _$LogoutAllResponseStatusEnumSerializer();

class _$LogoutAllResponseStatusEnumSerializer
    implements PrimitiveSerializer<LogoutAllResponseStatusEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'loggedOutAll': 'logged_out_all',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'logged_out_all': 'loggedOutAll',
  };

  @override
  final Iterable<Type> types = const <Type>[LogoutAllResponseStatusEnum];
  @override
  final String wireName = 'LogoutAllResponseStatusEnum';

  @override
  Object serialize(Serializers serializers, LogoutAllResponseStatusEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  LogoutAllResponseStatusEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      LogoutAllResponseStatusEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$LogoutAllResponse extends LogoutAllResponse {
  @override
  final int revokedSessions;
  @override
  final LogoutAllResponseStatusEnum? status;

  factory _$LogoutAllResponse(
          [void Function(LogoutAllResponseBuilder)? updates]) =>
      (LogoutAllResponseBuilder()..update(updates))._build();

  _$LogoutAllResponse._({required this.revokedSessions, this.status})
      : super._();
  @override
  LogoutAllResponse rebuild(void Function(LogoutAllResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  LogoutAllResponseBuilder toBuilder() =>
      LogoutAllResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is LogoutAllResponse &&
        revokedSessions == other.revokedSessions &&
        status == other.status;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, revokedSessions.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'LogoutAllResponse')
          ..add('revokedSessions', revokedSessions)
          ..add('status', status))
        .toString();
  }
}

class LogoutAllResponseBuilder
    implements Builder<LogoutAllResponse, LogoutAllResponseBuilder> {
  _$LogoutAllResponse? _$v;

  int? _revokedSessions;
  int? get revokedSessions => _$this._revokedSessions;
  set revokedSessions(int? revokedSessions) =>
      _$this._revokedSessions = revokedSessions;

  LogoutAllResponseStatusEnum? _status;
  LogoutAllResponseStatusEnum? get status => _$this._status;
  set status(LogoutAllResponseStatusEnum? status) => _$this._status = status;

  LogoutAllResponseBuilder() {
    LogoutAllResponse._defaults(this);
  }

  LogoutAllResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _revokedSessions = $v.revokedSessions;
      _status = $v.status;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(LogoutAllResponse other) {
    _$v = other as _$LogoutAllResponse;
  }

  @override
  void update(void Function(LogoutAllResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  LogoutAllResponse build() => _build();

  _$LogoutAllResponse _build() {
    final _$result = _$v ??
        _$LogoutAllResponse._(
          revokedSessions: BuiltValueNullFieldError.checkNotNull(
              revokedSessions, r'LogoutAllResponse', 'revokedSessions'),
          status: status,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
