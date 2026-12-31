// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'refresh_body.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const RefreshBodyPlatformEnum _$refreshBodyPlatformEnum_ios =
    const RefreshBodyPlatformEnum._('ios');
const RefreshBodyPlatformEnum _$refreshBodyPlatformEnum_android =
    const RefreshBodyPlatformEnum._('android');
const RefreshBodyPlatformEnum _$refreshBodyPlatformEnum_web =
    const RefreshBodyPlatformEnum._('web');

RefreshBodyPlatformEnum _$refreshBodyPlatformEnumValueOf(String name) {
  switch (name) {
    case 'ios':
      return _$refreshBodyPlatformEnum_ios;
    case 'android':
      return _$refreshBodyPlatformEnum_android;
    case 'web':
      return _$refreshBodyPlatformEnum_web;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<RefreshBodyPlatformEnum> _$refreshBodyPlatformEnumValues =
    BuiltSet<RefreshBodyPlatformEnum>(const <RefreshBodyPlatformEnum>[
  _$refreshBodyPlatformEnum_ios,
  _$refreshBodyPlatformEnum_android,
  _$refreshBodyPlatformEnum_web,
]);

Serializer<RefreshBodyPlatformEnum> _$refreshBodyPlatformEnumSerializer =
    _$RefreshBodyPlatformEnumSerializer();

class _$RefreshBodyPlatformEnumSerializer
    implements PrimitiveSerializer<RefreshBodyPlatformEnum> {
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
  final Iterable<Type> types = const <Type>[RefreshBodyPlatformEnum];
  @override
  final String wireName = 'RefreshBodyPlatformEnum';

  @override
  Object serialize(Serializers serializers, RefreshBodyPlatformEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  RefreshBodyPlatformEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      RefreshBodyPlatformEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$RefreshBody extends RefreshBody {
  @override
  final String? appVersion;
  @override
  final String? device;
  @override
  final String? deviceId;
  @override
  final RefreshBodyPlatformEnum? platform;
  @override
  final String refreshToken;

  factory _$RefreshBody([void Function(RefreshBodyBuilder)? updates]) =>
      (RefreshBodyBuilder()..update(updates))._build();

  _$RefreshBody._(
      {this.appVersion,
      this.device,
      this.deviceId,
      this.platform,
      required this.refreshToken})
      : super._();
  @override
  RefreshBody rebuild(void Function(RefreshBodyBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RefreshBodyBuilder toBuilder() => RefreshBodyBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RefreshBody &&
        appVersion == other.appVersion &&
        device == other.device &&
        deviceId == other.deviceId &&
        platform == other.platform &&
        refreshToken == other.refreshToken;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, appVersion.hashCode);
    _$hash = $jc(_$hash, device.hashCode);
    _$hash = $jc(_$hash, deviceId.hashCode);
    _$hash = $jc(_$hash, platform.hashCode);
    _$hash = $jc(_$hash, refreshToken.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'RefreshBody')
          ..add('appVersion', appVersion)
          ..add('device', device)
          ..add('deviceId', deviceId)
          ..add('platform', platform)
          ..add('refreshToken', refreshToken))
        .toString();
  }
}

class RefreshBodyBuilder implements Builder<RefreshBody, RefreshBodyBuilder> {
  _$RefreshBody? _$v;

  String? _appVersion;
  String? get appVersion => _$this._appVersion;
  set appVersion(String? appVersion) => _$this._appVersion = appVersion;

  String? _device;
  String? get device => _$this._device;
  set device(String? device) => _$this._device = device;

  String? _deviceId;
  String? get deviceId => _$this._deviceId;
  set deviceId(String? deviceId) => _$this._deviceId = deviceId;

  RefreshBodyPlatformEnum? _platform;
  RefreshBodyPlatformEnum? get platform => _$this._platform;
  set platform(RefreshBodyPlatformEnum? platform) =>
      _$this._platform = platform;

  String? _refreshToken;
  String? get refreshToken => _$this._refreshToken;
  set refreshToken(String? refreshToken) => _$this._refreshToken = refreshToken;

  RefreshBodyBuilder() {
    RefreshBody._defaults(this);
  }

  RefreshBodyBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _appVersion = $v.appVersion;
      _device = $v.device;
      _deviceId = $v.deviceId;
      _platform = $v.platform;
      _refreshToken = $v.refreshToken;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RefreshBody other) {
    _$v = other as _$RefreshBody;
  }

  @override
  void update(void Function(RefreshBodyBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RefreshBody build() => _build();

  _$RefreshBody _build() {
    final _$result = _$v ??
        _$RefreshBody._(
          appVersion: appVersion,
          device: device,
          deviceId: deviceId,
          platform: platform,
          refreshToken: BuiltValueNullFieldError.checkNotNull(
              refreshToken, r'RefreshBody', 'refreshToken'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
