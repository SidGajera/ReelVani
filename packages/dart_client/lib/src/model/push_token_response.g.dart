// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'push_token_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const PushTokenResponsePlatformEnum _$pushTokenResponsePlatformEnum_ios =
    const PushTokenResponsePlatformEnum._('ios');
const PushTokenResponsePlatformEnum _$pushTokenResponsePlatformEnum_android =
    const PushTokenResponsePlatformEnum._('android');
const PushTokenResponsePlatformEnum _$pushTokenResponsePlatformEnum_web =
    const PushTokenResponsePlatformEnum._('web');

PushTokenResponsePlatformEnum _$pushTokenResponsePlatformEnumValueOf(
    String name) {
  switch (name) {
    case 'ios':
      return _$pushTokenResponsePlatformEnum_ios;
    case 'android':
      return _$pushTokenResponsePlatformEnum_android;
    case 'web':
      return _$pushTokenResponsePlatformEnum_web;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<PushTokenResponsePlatformEnum>
    _$pushTokenResponsePlatformEnumValues = BuiltSet<
        PushTokenResponsePlatformEnum>(const <PushTokenResponsePlatformEnum>[
  _$pushTokenResponsePlatformEnum_ios,
  _$pushTokenResponsePlatformEnum_android,
  _$pushTokenResponsePlatformEnum_web,
]);

Serializer<PushTokenResponsePlatformEnum>
    _$pushTokenResponsePlatformEnumSerializer =
    _$PushTokenResponsePlatformEnumSerializer();

class _$PushTokenResponsePlatformEnumSerializer
    implements PrimitiveSerializer<PushTokenResponsePlatformEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'ios': 'ios',
    'android': 'android',
    'web': 'web',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'ios': 'ios',
    'android': 'android',
    'web': 'web',
  };

  @override
  final Iterable<Type> types = const <Type>[PushTokenResponsePlatformEnum];
  @override
  final String wireName = 'PushTokenResponsePlatformEnum';

  @override
  Object serialize(
          Serializers serializers, PushTokenResponsePlatformEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  PushTokenResponsePlatformEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      PushTokenResponsePlatformEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$PushTokenResponse extends PushTokenResponse {
  @override
  final String id;
  @override
  final DateTime lastSeenAt;
  @override
  final PushTokenResponsePlatformEnum platform;
  @override
  final String? sessionId;

  factory _$PushTokenResponse(
          [void Function(PushTokenResponseBuilder)? updates]) =>
      (PushTokenResponseBuilder()..update(updates))._build();

  _$PushTokenResponse._(
      {required this.id,
      required this.lastSeenAt,
      required this.platform,
      this.sessionId})
      : super._();
  @override
  PushTokenResponse rebuild(void Function(PushTokenResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PushTokenResponseBuilder toBuilder() =>
      PushTokenResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PushTokenResponse &&
        id == other.id &&
        lastSeenAt == other.lastSeenAt &&
        platform == other.platform &&
        sessionId == other.sessionId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, lastSeenAt.hashCode);
    _$hash = $jc(_$hash, platform.hashCode);
    _$hash = $jc(_$hash, sessionId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PushTokenResponse')
          ..add('id', id)
          ..add('lastSeenAt', lastSeenAt)
          ..add('platform', platform)
          ..add('sessionId', sessionId))
        .toString();
  }
}

class PushTokenResponseBuilder
    implements Builder<PushTokenResponse, PushTokenResponseBuilder> {
  _$PushTokenResponse? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  DateTime? _lastSeenAt;
  DateTime? get lastSeenAt => _$this._lastSeenAt;
  set lastSeenAt(DateTime? lastSeenAt) => _$this._lastSeenAt = lastSeenAt;

  PushTokenResponsePlatformEnum? _platform;
  PushTokenResponsePlatformEnum? get platform => _$this._platform;
  set platform(PushTokenResponsePlatformEnum? platform) =>
      _$this._platform = platform;

  String? _sessionId;
  String? get sessionId => _$this._sessionId;
  set sessionId(String? sessionId) => _$this._sessionId = sessionId;

  PushTokenResponseBuilder() {
    PushTokenResponse._defaults(this);
  }

  PushTokenResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _lastSeenAt = $v.lastSeenAt;
      _platform = $v.platform;
      _sessionId = $v.sessionId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PushTokenResponse other) {
    _$v = other as _$PushTokenResponse;
  }

  @override
  void update(void Function(PushTokenResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PushTokenResponse build() => _build();

  _$PushTokenResponse _build() {
    final _$result = _$v ??
        _$PushTokenResponse._(
          id: BuiltValueNullFieldError.checkNotNull(
              id, r'PushTokenResponse', 'id'),
          lastSeenAt: BuiltValueNullFieldError.checkNotNull(
              lastSeenAt, r'PushTokenResponse', 'lastSeenAt'),
          platform: BuiltValueNullFieldError.checkNotNull(
              platform, r'PushTokenResponse', 'platform'),
          sessionId: sessionId,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
