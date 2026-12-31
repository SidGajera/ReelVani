// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'marketing_event_body.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const MarketingEventBodyEventNameEnum
    _$marketingEventBodyEventNameEnum_pageView =
    const MarketingEventBodyEventNameEnum._('pageView');
const MarketingEventBodyEventNameEnum
    _$marketingEventBodyEventNameEnum_ctaClick =
    const MarketingEventBodyEventNameEnum._('ctaClick');
const MarketingEventBodyEventNameEnum
    _$marketingEventBodyEventNameEnum_waitlistSubmit =
    const MarketingEventBodyEventNameEnum._('waitlistSubmit');

MarketingEventBodyEventNameEnum _$marketingEventBodyEventNameEnumValueOf(
    String name) {
  switch (name) {
    case 'pageView':
      return _$marketingEventBodyEventNameEnum_pageView;
    case 'ctaClick':
      return _$marketingEventBodyEventNameEnum_ctaClick;
    case 'waitlistSubmit':
      return _$marketingEventBodyEventNameEnum_waitlistSubmit;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<MarketingEventBodyEventNameEnum>
    _$marketingEventBodyEventNameEnumValues = BuiltSet<
        MarketingEventBodyEventNameEnum>(const <MarketingEventBodyEventNameEnum>[
  _$marketingEventBodyEventNameEnum_pageView,
  _$marketingEventBodyEventNameEnum_ctaClick,
  _$marketingEventBodyEventNameEnum_waitlistSubmit,
]);

Serializer<MarketingEventBodyEventNameEnum>
    _$marketingEventBodyEventNameEnumSerializer =
    _$MarketingEventBodyEventNameEnumSerializer();

class _$MarketingEventBodyEventNameEnumSerializer
    implements PrimitiveSerializer<MarketingEventBodyEventNameEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'pageView': 'page_view',
    'ctaClick': 'cta_click',
    'waitlistSubmit': 'waitlist_submit',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'page_view': 'pageView',
    'cta_click': 'ctaClick',
    'waitlist_submit': 'waitlistSubmit',
  };

  @override
  final Iterable<Type> types = const <Type>[MarketingEventBodyEventNameEnum];
  @override
  final String wireName = 'MarketingEventBodyEventNameEnum';

  @override
  Object serialize(
          Serializers serializers, MarketingEventBodyEventNameEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  MarketingEventBodyEventNameEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      MarketingEventBodyEventNameEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$MarketingEventBody extends MarketingEventBody {
  @override
  final MarketingEventBodyEventNameEnum eventName;
  @override
  final String? label;
  @override
  final String path;
  @override
  final String? referrerHost;

  factory _$MarketingEventBody(
          [void Function(MarketingEventBodyBuilder)? updates]) =>
      (MarketingEventBodyBuilder()..update(updates))._build();

  _$MarketingEventBody._(
      {required this.eventName,
      this.label,
      required this.path,
      this.referrerHost})
      : super._();
  @override
  MarketingEventBody rebuild(
          void Function(MarketingEventBodyBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MarketingEventBodyBuilder toBuilder() =>
      MarketingEventBodyBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MarketingEventBody &&
        eventName == other.eventName &&
        label == other.label &&
        path == other.path &&
        referrerHost == other.referrerHost;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, eventName.hashCode);
    _$hash = $jc(_$hash, label.hashCode);
    _$hash = $jc(_$hash, path.hashCode);
    _$hash = $jc(_$hash, referrerHost.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MarketingEventBody')
          ..add('eventName', eventName)
          ..add('label', label)
          ..add('path', path)
          ..add('referrerHost', referrerHost))
        .toString();
  }
}

class MarketingEventBodyBuilder
    implements Builder<MarketingEventBody, MarketingEventBodyBuilder> {
  _$MarketingEventBody? _$v;

  MarketingEventBodyEventNameEnum? _eventName;
  MarketingEventBodyEventNameEnum? get eventName => _$this._eventName;
  set eventName(MarketingEventBodyEventNameEnum? eventName) =>
      _$this._eventName = eventName;

  String? _label;
  String? get label => _$this._label;
  set label(String? label) => _$this._label = label;

  String? _path;
  String? get path => _$this._path;
  set path(String? path) => _$this._path = path;

  String? _referrerHost;
  String? get referrerHost => _$this._referrerHost;
  set referrerHost(String? referrerHost) => _$this._referrerHost = referrerHost;

  MarketingEventBodyBuilder() {
    MarketingEventBody._defaults(this);
  }

  MarketingEventBodyBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _eventName = $v.eventName;
      _label = $v.label;
      _path = $v.path;
      _referrerHost = $v.referrerHost;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MarketingEventBody other) {
    _$v = other as _$MarketingEventBody;
  }

  @override
  void update(void Function(MarketingEventBodyBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MarketingEventBody build() => _build();

  _$MarketingEventBody _build() {
    final _$result = _$v ??
        _$MarketingEventBody._(
          eventName: BuiltValueNullFieldError.checkNotNull(
              eventName, r'MarketingEventBody', 'eventName'),
          label: label,
          path: BuiltValueNullFieldError.checkNotNull(
              path, r'MarketingEventBody', 'path'),
          referrerHost: referrerHost,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
