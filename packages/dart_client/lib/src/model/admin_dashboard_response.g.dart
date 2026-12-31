// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_dashboard_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AdminDashboardResponse extends AdminDashboardResponse {
  @override
  final bool capAlert80pct;
  @override
  final bool effectiveAiEnabled;
  @override
  final int globalMonthlyCapMicro;
  @override
  final int globalMonthlySpentMicro;
  @override
  final BuiltList<ProviderStatusItem> providers;
  @override
  final BuiltList<RouteItem> routes;
  @override
  final BuiltList<String> warnings;

  factory _$AdminDashboardResponse(
          [void Function(AdminDashboardResponseBuilder)? updates]) =>
      (AdminDashboardResponseBuilder()..update(updates))._build();

  _$AdminDashboardResponse._(
      {required this.capAlert80pct,
      required this.effectiveAiEnabled,
      required this.globalMonthlyCapMicro,
      required this.globalMonthlySpentMicro,
      required this.providers,
      required this.routes,
      required this.warnings})
      : super._();
  @override
  AdminDashboardResponse rebuild(
          void Function(AdminDashboardResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AdminDashboardResponseBuilder toBuilder() =>
      AdminDashboardResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AdminDashboardResponse &&
        capAlert80pct == other.capAlert80pct &&
        effectiveAiEnabled == other.effectiveAiEnabled &&
        globalMonthlyCapMicro == other.globalMonthlyCapMicro &&
        globalMonthlySpentMicro == other.globalMonthlySpentMicro &&
        providers == other.providers &&
        routes == other.routes &&
        warnings == other.warnings;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, capAlert80pct.hashCode);
    _$hash = $jc(_$hash, effectiveAiEnabled.hashCode);
    _$hash = $jc(_$hash, globalMonthlyCapMicro.hashCode);
    _$hash = $jc(_$hash, globalMonthlySpentMicro.hashCode);
    _$hash = $jc(_$hash, providers.hashCode);
    _$hash = $jc(_$hash, routes.hashCode);
    _$hash = $jc(_$hash, warnings.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AdminDashboardResponse')
          ..add('capAlert80pct', capAlert80pct)
          ..add('effectiveAiEnabled', effectiveAiEnabled)
          ..add('globalMonthlyCapMicro', globalMonthlyCapMicro)
          ..add('globalMonthlySpentMicro', globalMonthlySpentMicro)
          ..add('providers', providers)
          ..add('routes', routes)
          ..add('warnings', warnings))
        .toString();
  }
}

class AdminDashboardResponseBuilder
    implements Builder<AdminDashboardResponse, AdminDashboardResponseBuilder> {
  _$AdminDashboardResponse? _$v;

  bool? _capAlert80pct;
  bool? get capAlert80pct => _$this._capAlert80pct;
  set capAlert80pct(bool? capAlert80pct) =>
      _$this._capAlert80pct = capAlert80pct;

  bool? _effectiveAiEnabled;
  bool? get effectiveAiEnabled => _$this._effectiveAiEnabled;
  set effectiveAiEnabled(bool? effectiveAiEnabled) =>
      _$this._effectiveAiEnabled = effectiveAiEnabled;

  int? _globalMonthlyCapMicro;
  int? get globalMonthlyCapMicro => _$this._globalMonthlyCapMicro;
  set globalMonthlyCapMicro(int? globalMonthlyCapMicro) =>
      _$this._globalMonthlyCapMicro = globalMonthlyCapMicro;

  int? _globalMonthlySpentMicro;
  int? get globalMonthlySpentMicro => _$this._globalMonthlySpentMicro;
  set globalMonthlySpentMicro(int? globalMonthlySpentMicro) =>
      _$this._globalMonthlySpentMicro = globalMonthlySpentMicro;

  ListBuilder<ProviderStatusItem>? _providers;
  ListBuilder<ProviderStatusItem> get providers =>
      _$this._providers ??= ListBuilder<ProviderStatusItem>();
  set providers(ListBuilder<ProviderStatusItem>? providers) =>
      _$this._providers = providers;

  ListBuilder<RouteItem>? _routes;
  ListBuilder<RouteItem> get routes =>
      _$this._routes ??= ListBuilder<RouteItem>();
  set routes(ListBuilder<RouteItem>? routes) => _$this._routes = routes;

  ListBuilder<String>? _warnings;
  ListBuilder<String> get warnings =>
      _$this._warnings ??= ListBuilder<String>();
  set warnings(ListBuilder<String>? warnings) => _$this._warnings = warnings;

  AdminDashboardResponseBuilder() {
    AdminDashboardResponse._defaults(this);
  }

  AdminDashboardResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _capAlert80pct = $v.capAlert80pct;
      _effectiveAiEnabled = $v.effectiveAiEnabled;
      _globalMonthlyCapMicro = $v.globalMonthlyCapMicro;
      _globalMonthlySpentMicro = $v.globalMonthlySpentMicro;
      _providers = $v.providers.toBuilder();
      _routes = $v.routes.toBuilder();
      _warnings = $v.warnings.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AdminDashboardResponse other) {
    _$v = other as _$AdminDashboardResponse;
  }

  @override
  void update(void Function(AdminDashboardResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AdminDashboardResponse build() => _build();

  _$AdminDashboardResponse _build() {
    _$AdminDashboardResponse _$result;
    try {
      _$result = _$v ??
          _$AdminDashboardResponse._(
            capAlert80pct: BuiltValueNullFieldError.checkNotNull(
                capAlert80pct, r'AdminDashboardResponse', 'capAlert80pct'),
            effectiveAiEnabled: BuiltValueNullFieldError.checkNotNull(
                effectiveAiEnabled,
                r'AdminDashboardResponse',
                'effectiveAiEnabled'),
            globalMonthlyCapMicro: BuiltValueNullFieldError.checkNotNull(
                globalMonthlyCapMicro,
                r'AdminDashboardResponse',
                'globalMonthlyCapMicro'),
            globalMonthlySpentMicro: BuiltValueNullFieldError.checkNotNull(
                globalMonthlySpentMicro,
                r'AdminDashboardResponse',
                'globalMonthlySpentMicro'),
            providers: providers.build(),
            routes: routes.build(),
            warnings: warnings.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'providers';
        providers.build();
        _$failedField = 'routes';
        routes.build();
        _$failedField = 'warnings';
        warnings.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'AdminDashboardResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
