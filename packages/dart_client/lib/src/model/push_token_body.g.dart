// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'push_token_body.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const PushTokenBodyPlatformEnum _$pushTokenBodyPlatformEnum_ios =
    const PushTokenBodyPlatformEnum._('ios');
const PushTokenBodyPlatformEnum _$pushTokenBodyPlatformEnum_android =
    const PushTokenBodyPlatformEnum._('android');
const PushTokenBodyPlatformEnum _$pushTokenBodyPlatformEnum_web =
    const PushTokenBodyPlatformEnum._('web');

PushTokenBodyPlatformEnum _$pushTokenBodyPlatformEnumValueOf(String name) {
  switch (name) {
    case 'ios':
      return _$pushTokenBodyPlatformEnum_ios;
    case 'android':
      return _$pushTokenBodyPlatformEnum_android;
    case 'web':
      return _$pushTokenBodyPlatformEnum_web;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<PushTokenBodyPlatformEnum> _$pushTokenBodyPlatformEnumValues =
    BuiltSet<PushTokenBodyPlatformEnum>(const <PushTokenBodyPlatformEnum>[
  _$pushTokenBodyPlatformEnum_ios,
  _$pushTokenBodyPlatformEnum_android,
  _$pushTokenBodyPlatformEnum_web,
]);

Serializer<PushTokenBodyPlatformEnum> _$pushTokenBodyPlatformEnumSerializer =
    _$PushTokenBodyPlatformEnumSerializer();

class _$PushTokenBodyPlatformEnumSerializer
    implements PrimitiveSerializer<PushTokenBodyPlatformEnum> {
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
  final Iterable<Type> types = const <Type>[PushTokenBodyPlatformEnum];
  @override
  final String wireName = 'PushTokenBodyPlatformEnum';

  @override
  Object serialize(Serializers serializers, PushTokenBodyPlatformEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  PushTokenBodyPlatformEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      PushTokenBodyPlatformEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$PushTokenBody extends PushTokenBody {
  @override
  final PushTokenBodyPlatformEnum platform;
  @override
  final String token;

  factory _$PushTokenBody([void Function(PushTokenBodyBuilder)? updates]) =>
      (PushTokenBodyBuilder()..update(updates))._build();

  _$PushTokenBody._({required this.platform, required this.token}) : super._();
  @override
  PushTokenBody rebuild(void Function(PushTokenBodyBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PushTokenBodyBuilder toBuilder() => PushTokenBodyBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PushTokenBody &&
        platform == other.platform &&
        token == other.token;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, platform.hashCode);
    _$hash = $jc(_$hash, token.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PushTokenBody')
          ..add('platform', platform)
          ..add('token', token))
        .toString();
  }
}

class PushTokenBodyBuilder
    implements Builder<PushTokenBody, PushTokenBodyBuilder> {
  _$PushTokenBody? _$v;

  PushTokenBodyPlatformEnum? _platform;
  PushTokenBodyPlatformEnum? get platform => _$this._platform;
  set platform(PushTokenBodyPlatformEnum? platform) =>
      _$this._platform = platform;

  String? _token;
  String? get token => _$this._token;
  set token(String? token) => _$this._token = token;

  PushTokenBodyBuilder() {
    PushTokenBody._defaults(this);
  }

  PushTokenBodyBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _platform = $v.platform;
      _token = $v.token;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PushTokenBody other) {
    _$v = other as _$PushTokenBody;
  }

  @override
  void update(void Function(PushTokenBodyBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PushTokenBody build() => _build();

  _$PushTokenBody _build() {
    final _$result = _$v ??
        _$PushTokenBody._(
          platform: BuiltValueNullFieldError.checkNotNull(
              platform, r'PushTokenBody', 'platform'),
          token: BuiltValueNullFieldError.checkNotNull(
              token, r'PushTokenBody', 'token'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
