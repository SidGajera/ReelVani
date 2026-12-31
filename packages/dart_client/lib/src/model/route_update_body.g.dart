// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'route_update_body.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const RouteUpdateBodyProviderOrderEnum
    _$routeUpdateBodyProviderOrderEnum_openai =
    const RouteUpdateBodyProviderOrderEnum._('openai');
const RouteUpdateBodyProviderOrderEnum
    _$routeUpdateBodyProviderOrderEnum_gemini =
    const RouteUpdateBodyProviderOrderEnum._('gemini');
const RouteUpdateBodyProviderOrderEnum
    _$routeUpdateBodyProviderOrderEnum_claude =
    const RouteUpdateBodyProviderOrderEnum._('claude');

RouteUpdateBodyProviderOrderEnum _$routeUpdateBodyProviderOrderEnumValueOf(
    String name) {
  switch (name) {
    case 'openai':
      return _$routeUpdateBodyProviderOrderEnum_openai;
    case 'gemini':
      return _$routeUpdateBodyProviderOrderEnum_gemini;
    case 'claude':
      return _$routeUpdateBodyProviderOrderEnum_claude;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<RouteUpdateBodyProviderOrderEnum>
    _$routeUpdateBodyProviderOrderEnumValues = BuiltSet<
        RouteUpdateBodyProviderOrderEnum>(const <RouteUpdateBodyProviderOrderEnum>[
  _$routeUpdateBodyProviderOrderEnum_openai,
  _$routeUpdateBodyProviderOrderEnum_gemini,
  _$routeUpdateBodyProviderOrderEnum_claude,
]);

Serializer<RouteUpdateBodyProviderOrderEnum>
    _$routeUpdateBodyProviderOrderEnumSerializer =
    _$RouteUpdateBodyProviderOrderEnumSerializer();

class _$RouteUpdateBodyProviderOrderEnumSerializer
    implements PrimitiveSerializer<RouteUpdateBodyProviderOrderEnum> {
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
  final Iterable<Type> types = const <Type>[RouteUpdateBodyProviderOrderEnum];
  @override
  final String wireName = 'RouteUpdateBodyProviderOrderEnum';

  @override
  Object serialize(
          Serializers serializers, RouteUpdateBodyProviderOrderEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  RouteUpdateBodyProviderOrderEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      RouteUpdateBodyProviderOrderEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$RouteUpdateBody extends RouteUpdateBody {
  @override
  final bool? enabled;
  @override
  final int? maxCostMicroPerCall;
  @override
  final BuiltList<RouteUpdateBodyProviderOrderEnum> providerOrder;

  factory _$RouteUpdateBody([void Function(RouteUpdateBodyBuilder)? updates]) =>
      (RouteUpdateBodyBuilder()..update(updates))._build();

  _$RouteUpdateBody._(
      {this.enabled, this.maxCostMicroPerCall, required this.providerOrder})
      : super._();
  @override
  RouteUpdateBody rebuild(void Function(RouteUpdateBodyBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RouteUpdateBodyBuilder toBuilder() => RouteUpdateBodyBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RouteUpdateBody &&
        enabled == other.enabled &&
        maxCostMicroPerCall == other.maxCostMicroPerCall &&
        providerOrder == other.providerOrder;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, enabled.hashCode);
    _$hash = $jc(_$hash, maxCostMicroPerCall.hashCode);
    _$hash = $jc(_$hash, providerOrder.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'RouteUpdateBody')
          ..add('enabled', enabled)
          ..add('maxCostMicroPerCall', maxCostMicroPerCall)
          ..add('providerOrder', providerOrder))
        .toString();
  }
}

class RouteUpdateBodyBuilder
    implements Builder<RouteUpdateBody, RouteUpdateBodyBuilder> {
  _$RouteUpdateBody? _$v;

  bool? _enabled;
  bool? get enabled => _$this._enabled;
  set enabled(bool? enabled) => _$this._enabled = enabled;

  int? _maxCostMicroPerCall;
  int? get maxCostMicroPerCall => _$this._maxCostMicroPerCall;
  set maxCostMicroPerCall(int? maxCostMicroPerCall) =>
      _$this._maxCostMicroPerCall = maxCostMicroPerCall;

  ListBuilder<RouteUpdateBodyProviderOrderEnum>? _providerOrder;
  ListBuilder<RouteUpdateBodyProviderOrderEnum> get providerOrder =>
      _$this._providerOrder ??= ListBuilder<RouteUpdateBodyProviderOrderEnum>();
  set providerOrder(
          ListBuilder<RouteUpdateBodyProviderOrderEnum>? providerOrder) =>
      _$this._providerOrder = providerOrder;

  RouteUpdateBodyBuilder() {
    RouteUpdateBody._defaults(this);
  }

  RouteUpdateBodyBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _enabled = $v.enabled;
      _maxCostMicroPerCall = $v.maxCostMicroPerCall;
      _providerOrder = $v.providerOrder.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RouteUpdateBody other) {
    _$v = other as _$RouteUpdateBody;
  }

  @override
  void update(void Function(RouteUpdateBodyBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RouteUpdateBody build() => _build();

  _$RouteUpdateBody _build() {
    _$RouteUpdateBody _$result;
    try {
      _$result = _$v ??
          _$RouteUpdateBody._(
            enabled: enabled,
            maxCostMicroPerCall: maxCostMicroPerCall,
            providerOrder: providerOrder.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'providerOrder';
        providerOrder.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'RouteUpdateBody', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
