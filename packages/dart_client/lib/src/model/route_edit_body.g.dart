// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'route_edit_body.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const RouteEditBodyProviderOrderEnum _$routeEditBodyProviderOrderEnum_openai =
    const RouteEditBodyProviderOrderEnum._('openai');
const RouteEditBodyProviderOrderEnum _$routeEditBodyProviderOrderEnum_gemini =
    const RouteEditBodyProviderOrderEnum._('gemini');
const RouteEditBodyProviderOrderEnum _$routeEditBodyProviderOrderEnum_claude =
    const RouteEditBodyProviderOrderEnum._('claude');

RouteEditBodyProviderOrderEnum _$routeEditBodyProviderOrderEnumValueOf(
    String name) {
  switch (name) {
    case 'openai':
      return _$routeEditBodyProviderOrderEnum_openai;
    case 'gemini':
      return _$routeEditBodyProviderOrderEnum_gemini;
    case 'claude':
      return _$routeEditBodyProviderOrderEnum_claude;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<RouteEditBodyProviderOrderEnum>
    _$routeEditBodyProviderOrderEnumValues = BuiltSet<
        RouteEditBodyProviderOrderEnum>(const <RouteEditBodyProviderOrderEnum>[
  _$routeEditBodyProviderOrderEnum_openai,
  _$routeEditBodyProviderOrderEnum_gemini,
  _$routeEditBodyProviderOrderEnum_claude,
]);

Serializer<RouteEditBodyProviderOrderEnum>
    _$routeEditBodyProviderOrderEnumSerializer =
    _$RouteEditBodyProviderOrderEnumSerializer();

class _$RouteEditBodyProviderOrderEnumSerializer
    implements PrimitiveSerializer<RouteEditBodyProviderOrderEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'openai': 'openai',
    'gemini': 'gemini',
    'claude': 'claude',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'openai': 'openai',
    'gemini': 'gemini',
    'claude': 'claude',
  };

  @override
  final Iterable<Type> types = const <Type>[RouteEditBodyProviderOrderEnum];
  @override
  final String wireName = 'RouteEditBodyProviderOrderEnum';

  @override
  Object serialize(
          Serializers serializers, RouteEditBodyProviderOrderEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  RouteEditBodyProviderOrderEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      RouteEditBodyProviderOrderEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$RouteEditBody extends RouteEditBody {
  @override
  final bool? enabled;
  @override
  final int? maxCostMicroPerCall;
  @override
  final BuiltList<RouteEditBodyProviderOrderEnum> providerOrder;
  @override
  final String? reason;

  factory _$RouteEditBody([void Function(RouteEditBodyBuilder)? updates]) =>
      (RouteEditBodyBuilder()..update(updates))._build();

  _$RouteEditBody._(
      {this.enabled,
      this.maxCostMicroPerCall,
      required this.providerOrder,
      this.reason})
      : super._();
  @override
  RouteEditBody rebuild(void Function(RouteEditBodyBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RouteEditBodyBuilder toBuilder() => RouteEditBodyBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RouteEditBody &&
        enabled == other.enabled &&
        maxCostMicroPerCall == other.maxCostMicroPerCall &&
        providerOrder == other.providerOrder &&
        reason == other.reason;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, enabled.hashCode);
    _$hash = $jc(_$hash, maxCostMicroPerCall.hashCode);
    _$hash = $jc(_$hash, providerOrder.hashCode);
    _$hash = $jc(_$hash, reason.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'RouteEditBody')
          ..add('enabled', enabled)
          ..add('maxCostMicroPerCall', maxCostMicroPerCall)
          ..add('providerOrder', providerOrder)
          ..add('reason', reason))
        .toString();
  }
}

class RouteEditBodyBuilder
    implements Builder<RouteEditBody, RouteEditBodyBuilder> {
  _$RouteEditBody? _$v;

  bool? _enabled;
  bool? get enabled => _$this._enabled;
  set enabled(bool? enabled) => _$this._enabled = enabled;

  int? _maxCostMicroPerCall;
  int? get maxCostMicroPerCall => _$this._maxCostMicroPerCall;
  set maxCostMicroPerCall(int? maxCostMicroPerCall) =>
      _$this._maxCostMicroPerCall = maxCostMicroPerCall;

  ListBuilder<RouteEditBodyProviderOrderEnum>? _providerOrder;
  ListBuilder<RouteEditBodyProviderOrderEnum> get providerOrder =>
      _$this._providerOrder ??= ListBuilder<RouteEditBodyProviderOrderEnum>();
  set providerOrder(
          ListBuilder<RouteEditBodyProviderOrderEnum>? providerOrder) =>
      _$this._providerOrder = providerOrder;

  String? _reason;
  String? get reason => _$this._reason;
  set reason(String? reason) => _$this._reason = reason;

  RouteEditBodyBuilder() {
    RouteEditBody._defaults(this);
  }

  RouteEditBodyBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _enabled = $v.enabled;
      _maxCostMicroPerCall = $v.maxCostMicroPerCall;
      _providerOrder = $v.providerOrder.toBuilder();
      _reason = $v.reason;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RouteEditBody other) {
    _$v = other as _$RouteEditBody;
  }

  @override
  void update(void Function(RouteEditBodyBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RouteEditBody build() => _build();

  _$RouteEditBody _build() {
    _$RouteEditBody _$result;
    try {
      _$result = _$v ??
          _$RouteEditBody._(
            enabled: enabled,
            maxCostMicroPerCall: maxCostMicroPerCall,
            providerOrder: providerOrder.build(),
            reason: reason,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'providerOrder';
        providerOrder.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'RouteEditBody', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
