// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'waitlist_join_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const WaitlistJoinResponseStatusEnum _$waitlistJoinResponseStatusEnum_joined =
    const WaitlistJoinResponseStatusEnum._('joined');
const WaitlistJoinResponseStatusEnum
    _$waitlistJoinResponseStatusEnum_alreadyJoined =
    const WaitlistJoinResponseStatusEnum._('alreadyJoined');

WaitlistJoinResponseStatusEnum _$waitlistJoinResponseStatusEnumValueOf(
    String name) {
  switch (name) {
    case 'joined':
      return _$waitlistJoinResponseStatusEnum_joined;
    case 'alreadyJoined':
      return _$waitlistJoinResponseStatusEnum_alreadyJoined;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<WaitlistJoinResponseStatusEnum>
    _$waitlistJoinResponseStatusEnumValues = BuiltSet<
        WaitlistJoinResponseStatusEnum>(const <WaitlistJoinResponseStatusEnum>[
  _$waitlistJoinResponseStatusEnum_joined,
  _$waitlistJoinResponseStatusEnum_alreadyJoined,
]);

Serializer<WaitlistJoinResponseStatusEnum>
    _$waitlistJoinResponseStatusEnumSerializer =
    _$WaitlistJoinResponseStatusEnumSerializer();

class _$WaitlistJoinResponseStatusEnumSerializer
    implements PrimitiveSerializer<WaitlistJoinResponseStatusEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'joined': 'joined',
    'alreadyJoined': 'already_joined',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'joined': 'joined',
    'already_joined': 'alreadyJoined',
  };

  @override
  final Iterable<Type> types = const <Type>[WaitlistJoinResponseStatusEnum];
  @override
  final String wireName = 'WaitlistJoinResponseStatusEnum';

  @override
  Object serialize(
          Serializers serializers, WaitlistJoinResponseStatusEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  WaitlistJoinResponseStatusEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      WaitlistJoinResponseStatusEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$WaitlistJoinResponse extends WaitlistJoinResponse {
  @override
  final bool deduplicated;
  @override
  final String message;
  @override
  final WaitlistJoinResponseStatusEnum status;

  factory _$WaitlistJoinResponse(
          [void Function(WaitlistJoinResponseBuilder)? updates]) =>
      (WaitlistJoinResponseBuilder()..update(updates))._build();

  _$WaitlistJoinResponse._(
      {required this.deduplicated, required this.message, required this.status})
      : super._();
  @override
  WaitlistJoinResponse rebuild(
          void Function(WaitlistJoinResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  WaitlistJoinResponseBuilder toBuilder() =>
      WaitlistJoinResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is WaitlistJoinResponse &&
        deduplicated == other.deduplicated &&
        message == other.message &&
        status == other.status;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, deduplicated.hashCode);
    _$hash = $jc(_$hash, message.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'WaitlistJoinResponse')
          ..add('deduplicated', deduplicated)
          ..add('message', message)
          ..add('status', status))
        .toString();
  }
}

class WaitlistJoinResponseBuilder
    implements Builder<WaitlistJoinResponse, WaitlistJoinResponseBuilder> {
  _$WaitlistJoinResponse? _$v;

  bool? _deduplicated;
  bool? get deduplicated => _$this._deduplicated;
  set deduplicated(bool? deduplicated) => _$this._deduplicated = deduplicated;

  String? _message;
  String? get message => _$this._message;
  set message(String? message) => _$this._message = message;

  WaitlistJoinResponseStatusEnum? _status;
  WaitlistJoinResponseStatusEnum? get status => _$this._status;
  set status(WaitlistJoinResponseStatusEnum? status) => _$this._status = status;

  WaitlistJoinResponseBuilder() {
    WaitlistJoinResponse._defaults(this);
  }

  WaitlistJoinResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _deduplicated = $v.deduplicated;
      _message = $v.message;
      _status = $v.status;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(WaitlistJoinResponse other) {
    _$v = other as _$WaitlistJoinResponse;
  }

  @override
  void update(void Function(WaitlistJoinResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  WaitlistJoinResponse build() => _build();

  _$WaitlistJoinResponse _build() {
    final _$result = _$v ??
        _$WaitlistJoinResponse._(
          deduplicated: BuiltValueNullFieldError.checkNotNull(
              deduplicated, r'WaitlistJoinResponse', 'deduplicated'),
          message: BuiltValueNullFieldError.checkNotNull(
              message, r'WaitlistJoinResponse', 'message'),
          status: BuiltValueNullFieldError.checkNotNull(
              status, r'WaitlistJoinResponse', 'status'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
