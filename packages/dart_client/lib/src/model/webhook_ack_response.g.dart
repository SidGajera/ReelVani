// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'webhook_ack_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const WebhookAckResponseStatusEnum _$webhookAckResponseStatusEnum_accepted =
    const WebhookAckResponseStatusEnum._('accepted');
const WebhookAckResponseStatusEnum _$webhookAckResponseStatusEnum_duplicate =
    const WebhookAckResponseStatusEnum._('duplicate');
const WebhookAckResponseStatusEnum _$webhookAckResponseStatusEnum_ignored =
    const WebhookAckResponseStatusEnum._('ignored');

WebhookAckResponseStatusEnum _$webhookAckResponseStatusEnumValueOf(
    String name) {
  switch (name) {
    case 'accepted':
      return _$webhookAckResponseStatusEnum_accepted;
    case 'duplicate':
      return _$webhookAckResponseStatusEnum_duplicate;
    case 'ignored':
      return _$webhookAckResponseStatusEnum_ignored;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<WebhookAckResponseStatusEnum>
    _$webhookAckResponseStatusEnumValues =
    BuiltSet<WebhookAckResponseStatusEnum>(const <WebhookAckResponseStatusEnum>[
  _$webhookAckResponseStatusEnum_accepted,
  _$webhookAckResponseStatusEnum_duplicate,
  _$webhookAckResponseStatusEnum_ignored,
]);

Serializer<WebhookAckResponseStatusEnum>
    _$webhookAckResponseStatusEnumSerializer =
    _$WebhookAckResponseStatusEnumSerializer();

class _$WebhookAckResponseStatusEnumSerializer
    implements PrimitiveSerializer<WebhookAckResponseStatusEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'accepted': 'accepted',
    'duplicate': 'duplicate',
    'ignored': 'ignored',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'accepted': 'accepted',
    'duplicate': 'duplicate',
    'ignored': 'ignored',
  };

  @override
  final Iterable<Type> types = const <Type>[WebhookAckResponseStatusEnum];
  @override
  final String wireName = 'WebhookAckResponseStatusEnum';

  @override
  Object serialize(Serializers serializers, WebhookAckResponseStatusEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  WebhookAckResponseStatusEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      WebhookAckResponseStatusEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$WebhookAckResponse extends WebhookAckResponse {
  @override
  final String eventId;
  @override
  final String? provider;
  @override
  final WebhookAckResponseStatusEnum status;

  factory _$WebhookAckResponse(
          [void Function(WebhookAckResponseBuilder)? updates]) =>
      (WebhookAckResponseBuilder()..update(updates))._build();

  _$WebhookAckResponse._(
      {required this.eventId, this.provider, required this.status})
      : super._();
  @override
  WebhookAckResponse rebuild(
          void Function(WebhookAckResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  WebhookAckResponseBuilder toBuilder() =>
      WebhookAckResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is WebhookAckResponse &&
        eventId == other.eventId &&
        provider == other.provider &&
        status == other.status;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, eventId.hashCode);
    _$hash = $jc(_$hash, provider.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'WebhookAckResponse')
          ..add('eventId', eventId)
          ..add('provider', provider)
          ..add('status', status))
        .toString();
  }
}

class WebhookAckResponseBuilder
    implements Builder<WebhookAckResponse, WebhookAckResponseBuilder> {
  _$WebhookAckResponse? _$v;

  String? _eventId;
  String? get eventId => _$this._eventId;
  set eventId(String? eventId) => _$this._eventId = eventId;

  String? _provider;
  String? get provider => _$this._provider;
  set provider(String? provider) => _$this._provider = provider;

  WebhookAckResponseStatusEnum? _status;
  WebhookAckResponseStatusEnum? get status => _$this._status;
  set status(WebhookAckResponseStatusEnum? status) => _$this._status = status;

  WebhookAckResponseBuilder() {
    WebhookAckResponse._defaults(this);
  }

  WebhookAckResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _eventId = $v.eventId;
      _provider = $v.provider;
      _status = $v.status;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(WebhookAckResponse other) {
    _$v = other as _$WebhookAckResponse;
  }

  @override
  void update(void Function(WebhookAckResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  WebhookAckResponse build() => _build();

  _$WebhookAckResponse _build() {
    final _$result = _$v ??
        _$WebhookAckResponse._(
          eventId: BuiltValueNullFieldError.checkNotNull(
              eventId, r'WebhookAckResponse', 'eventId'),
          provider: provider,
          status: BuiltValueNullFieldError.checkNotNull(
              status, r'WebhookAckResponse', 'status'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
