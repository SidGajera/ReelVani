// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'otp_verify_body.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const OtpVerifyBodyPlatformEnum _$otpVerifyBodyPlatformEnum_ios =
    const OtpVerifyBodyPlatformEnum._('ios');
const OtpVerifyBodyPlatformEnum _$otpVerifyBodyPlatformEnum_android =
    const OtpVerifyBodyPlatformEnum._('android');
const OtpVerifyBodyPlatformEnum _$otpVerifyBodyPlatformEnum_web =
    const OtpVerifyBodyPlatformEnum._('web');

OtpVerifyBodyPlatformEnum _$otpVerifyBodyPlatformEnumValueOf(String name) {
  switch (name) {
    case 'ios':
      return _$otpVerifyBodyPlatformEnum_ios;
    case 'android':
      return _$otpVerifyBodyPlatformEnum_android;
    case 'web':
      return _$otpVerifyBodyPlatformEnum_web;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<OtpVerifyBodyPlatformEnum> _$otpVerifyBodyPlatformEnumValues =
    BuiltSet<OtpVerifyBodyPlatformEnum>(const <OtpVerifyBodyPlatformEnum>[
  _$otpVerifyBodyPlatformEnum_ios,
  _$otpVerifyBodyPlatformEnum_android,
  _$otpVerifyBodyPlatformEnum_web,
]);

Serializer<OtpVerifyBodyPlatformEnum> _$otpVerifyBodyPlatformEnumSerializer =
    _$OtpVerifyBodyPlatformEnumSerializer();

class _$OtpVerifyBodyPlatformEnumSerializer
    implements PrimitiveSerializer<OtpVerifyBodyPlatformEnum> {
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
  final Iterable<Type> types = const <Type>[OtpVerifyBodyPlatformEnum];
  @override
  final String wireName = 'OtpVerifyBodyPlatformEnum';

  @override
  Object serialize(Serializers serializers, OtpVerifyBodyPlatformEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  OtpVerifyBodyPlatformEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      OtpVerifyBodyPlatformEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$OtpVerifyBody extends OtpVerifyBody {
  @override
  final String? appVersion;
  @override
  final String code;
  @override
  final String? device;
  @override
  final String? deviceId;
  @override
  final String phoneE164;
  @override
  final OtpVerifyBodyPlatformEnum? platform;

  factory _$OtpVerifyBody([void Function(OtpVerifyBodyBuilder)? updates]) =>
      (OtpVerifyBodyBuilder()..update(updates))._build();

  _$OtpVerifyBody._(
      {this.appVersion,
      required this.code,
      this.device,
      this.deviceId,
      required this.phoneE164,
      this.platform})
      : super._();
  @override
  OtpVerifyBody rebuild(void Function(OtpVerifyBodyBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  OtpVerifyBodyBuilder toBuilder() => OtpVerifyBodyBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is OtpVerifyBody &&
        appVersion == other.appVersion &&
        code == other.code &&
        device == other.device &&
        deviceId == other.deviceId &&
        phoneE164 == other.phoneE164 &&
        platform == other.platform;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, appVersion.hashCode);
    _$hash = $jc(_$hash, code.hashCode);
    _$hash = $jc(_$hash, device.hashCode);
    _$hash = $jc(_$hash, deviceId.hashCode);
    _$hash = $jc(_$hash, phoneE164.hashCode);
    _$hash = $jc(_$hash, platform.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'OtpVerifyBody')
          ..add('appVersion', appVersion)
          ..add('code', code)
          ..add('device', device)
          ..add('deviceId', deviceId)
          ..add('phoneE164', phoneE164)
          ..add('platform', platform))
        .toString();
  }
}

class OtpVerifyBodyBuilder
    implements Builder<OtpVerifyBody, OtpVerifyBodyBuilder> {
  _$OtpVerifyBody? _$v;

  String? _appVersion;
  String? get appVersion => _$this._appVersion;
  set appVersion(String? appVersion) => _$this._appVersion = appVersion;

  String? _code;
  String? get code => _$this._code;
  set code(String? code) => _$this._code = code;

  String? _device;
  String? get device => _$this._device;
  set device(String? device) => _$this._device = device;

  String? _deviceId;
  String? get deviceId => _$this._deviceId;
  set deviceId(String? deviceId) => _$this._deviceId = deviceId;

  String? _phoneE164;
  String? get phoneE164 => _$this._phoneE164;
  set phoneE164(String? phoneE164) => _$this._phoneE164 = phoneE164;

  OtpVerifyBodyPlatformEnum? _platform;
  OtpVerifyBodyPlatformEnum? get platform => _$this._platform;
  set platform(OtpVerifyBodyPlatformEnum? platform) =>
      _$this._platform = platform;

  OtpVerifyBodyBuilder() {
    OtpVerifyBody._defaults(this);
  }

  OtpVerifyBodyBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _appVersion = $v.appVersion;
      _code = $v.code;
      _device = $v.device;
      _deviceId = $v.deviceId;
      _phoneE164 = $v.phoneE164;
      _platform = $v.platform;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(OtpVerifyBody other) {
    _$v = other as _$OtpVerifyBody;
  }

  @override
  void update(void Function(OtpVerifyBodyBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  OtpVerifyBody build() => _build();

  _$OtpVerifyBody _build() {
    final _$result = _$v ??
        _$OtpVerifyBody._(
          appVersion: appVersion,
          code: BuiltValueNullFieldError.checkNotNull(
              code, r'OtpVerifyBody', 'code'),
          device: device,
          deviceId: deviceId,
          phoneE164: BuiltValueNullFieldError.checkNotNull(
              phoneE164, r'OtpVerifyBody', 'phoneE164'),
          platform: platform,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
