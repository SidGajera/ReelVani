// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'route_item.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$RouteItem extends RouteItem {
  @override
  final bool enabled;
  @override
  final int maxCostMicroPerCall;
  @override
  final BuiltList<String> providerOrder;
  @override
  final String task;
  @override
  final String? warning;

  factory _$RouteItem([void Function(RouteItemBuilder)? updates]) =>
      (RouteItemBuilder()..update(updates))._build();

  _$RouteItem._(
      {required this.enabled,
      required this.maxCostMicroPerCall,
      required this.providerOrder,
      required this.task,
      this.warning})
      : super._();
  @override
  RouteItem rebuild(void Function(RouteItemBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RouteItemBuilder toBuilder() => RouteItemBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RouteItem &&
        enabled == other.enabled &&
        maxCostMicroPerCall == other.maxCostMicroPerCall &&
        providerOrder == other.providerOrder &&
        task == other.task &&
        warning == other.warning;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, enabled.hashCode);
    _$hash = $jc(_$hash, maxCostMicroPerCall.hashCode);
    _$hash = $jc(_$hash, providerOrder.hashCode);
    _$hash = $jc(_$hash, task.hashCode);
    _$hash = $jc(_$hash, warning.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'RouteItem')
          ..add('enabled', enabled)
          ..add('maxCostMicroPerCall', maxCostMicroPerCall)
          ..add('providerOrder', providerOrder)
          ..add('task', task)
          ..add('warning', warning))
        .toString();
  }
}

class RouteItemBuilder implements Builder<RouteItem, RouteItemBuilder> {
  _$RouteItem? _$v;

  bool? _enabled;
  bool? get enabled => _$this._enabled;
  set enabled(bool? enabled) => _$this._enabled = enabled;

  int? _maxCostMicroPerCall;
  int? get maxCostMicroPerCall => _$this._maxCostMicroPerCall;
  set maxCostMicroPerCall(int? maxCostMicroPerCall) =>
      _$this._maxCostMicroPerCall = maxCostMicroPerCall;

  ListBuilder<String>? _providerOrder;
  ListBuilder<String> get providerOrder =>
      _$this._providerOrder ??= ListBuilder<String>();
  set providerOrder(ListBuilder<String>? providerOrder) =>
      _$this._providerOrder = providerOrder;

  String? _task;
  String? get task => _$this._task;
  set task(String? task) => _$this._task = task;

  String? _warning;
  String? get warning => _$this._warning;
  set warning(String? warning) => _$this._warning = warning;

  RouteItemBuilder() {
    RouteItem._defaults(this);
  }

  RouteItemBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _enabled = $v.enabled;
      _maxCostMicroPerCall = $v.maxCostMicroPerCall;
      _providerOrder = $v.providerOrder.toBuilder();
      _task = $v.task;
      _warning = $v.warning;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RouteItem other) {
    _$v = other as _$RouteItem;
  }

  @override
  void update(void Function(RouteItemBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RouteItem build() => _build();

  _$RouteItem _build() {
    _$RouteItem _$result;
    try {
      _$result = _$v ??
          _$RouteItem._(
            enabled: BuiltValueNullFieldError.checkNotNull(
                enabled, r'RouteItem', 'enabled'),
            maxCostMicroPerCall: BuiltValueNullFieldError.checkNotNull(
                maxCostMicroPerCall, r'RouteItem', 'maxCostMicroPerCall'),
            providerOrder: providerOrder.build(),
            task: BuiltValueNullFieldError.checkNotNull(
                task, r'RouteItem', 'task'),
            warning: warning,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'providerOrder';
        providerOrder.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'RouteItem', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
