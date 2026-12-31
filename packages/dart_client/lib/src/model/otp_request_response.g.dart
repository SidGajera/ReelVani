// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'otp_request_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const OtpRequestResponseStatusEnum _$otpRequestResponseStatusEnum_queued =
    const OtpRequestResponseStatusEnum._('queued');

OtpRequestResponseStatusEnum _$otpRequestResponseStatusEnumValueOf(
    String name) {
  switch (name) {
    case 'queued':
      return _$otpRequestResponseStatusEnum_queued;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<OtpRequestResponseStatusEnum>
    _$otpRequestResponseStatusEnumValues =
    BuiltSet<OtpRequestResponseStatusEnum>(const <OtpRequestResponseStatusEnum>[
  _$otpRequestResponseStatusEnum_queued,
]);

Serializer<OtpRequestResponseStatusEnum>
    _$otpRequestResponseStatusEnumSerializer =
    _$OtpRequestResponseStatusEnumSerializer();

class _$OtpRequestResponseStatusEnumSerializer
    implements PrimitiveSerializer<OtpRequestResponseStatusEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'queued': 'queued',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'queued': 'queued',
  };

  @override
  final Iterable<Type> types = const <Type>[OtpRequestResponseStatusEnum];
  @override
  final String wireName = 'OtpRequestResponseStatusEnum';

  @override
  Object serialize(Serializers serializers, OtpRequestResponseStatusEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  OtpRequestResponseStatusEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      OtpRequestResponseStatusEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$OtpRequestResponse extends OtpRequestResponse {
  @override
  final int expiresInSeconds;
  @override
  final int resendAfterSeconds;
  @override
  final OtpRequestResponseStatusEnum? status;

  factory _$OtpRequestResponse(
          [void Function(OtpRequestResponseBuilder)? updates]) =>
      (OtpRequestResponseBuilder()..update(updates))._build();

  _$OtpRequestResponse._(
      {required this.expiresInSeconds,
      required this.resendAfterSeconds,
      this.status})
      : super._();
  @override
  OtpRequestResponse rebuild(
          void Function(OtpRequestResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  OtpRequestResponseBuilder toBuilder() =>
      OtpRequestResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is OtpRequestResponse &&
        expiresInSeconds == other.expiresInSeconds &&
        resendAfterSeconds == other.resendAfterSeconds &&
        status == other.status;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, expiresInSeconds.hashCode);
    _$hash = $jc(_$hash, resendAfterSeconds.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'OtpRequestResponse')
          ..add('expiresInSeconds', expiresInSeconds)
          ..add('resendAfterSeconds', resendAfterSeconds)
          ..add('status', status))
        .toString();
  }
}

class OtpRequestResponseBuilder
    implements Builder<OtpRequestResponse, OtpRequestResponseBuilder> {
  _$OtpRequestResponse? _$v;

  int? _expiresInSeconds;
  int? get expiresInSeconds => _$this._expiresInSeconds;
  set expiresInSeconds(int? expiresInSeconds) =>
      _$this._expiresInSeconds = expiresInSeconds;

  int? _resendAfterSeconds;
  int? get resendAfterSeconds => _$this._resendAfterSeconds;
  set resendAfterSeconds(int? resendAfterSeconds) =>
      _$this._resendAfterSeconds = resendAfterSeconds;

  OtpRequestResponseStatusEnum? _status;
  OtpRequestResponseStatusEnum? get status => _$this._status;
  set status(OtpRequestResponseStatusEnum? status) => _$this._status = status;

  OtpRequestResponseBuilder() {
    OtpRequestResponse._defaults(this);
  }

  OtpRequestResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _expiresInSeconds = $v.expiresInSeconds;
      _resendAfterSeconds = $v.resendAfterSeconds;
      _status = $v.status;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(OtpRequestResponse other) {
    _$v = other as _$OtpRequestResponse;
  }

  @override
  void update(void Function(OtpRequestResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  OtpRequestResponse build() => _build();

  _$OtpRequestResponse _build() {
    final _$result = _$v ??
        _$OtpRequestResponse._(
          expiresInSeconds: BuiltValueNullFieldError.checkNotNull(
              expiresInSeconds, r'OtpRequestResponse', 'expiresInSeconds'),
          resendAfterSeconds: BuiltValueNullFieldError.checkNotNull(
              resendAfterSeconds, r'OtpRequestResponse', 'resendAfterSeconds'),
          status: status,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
