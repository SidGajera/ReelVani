// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'kill_switch_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$KillSwitchResponse extends KillSwitchResponse {
  @override
  final bool dbEnabled;
  @override
  final bool effectiveEnabled;
  @override
  final bool envEnabled;

  factory _$KillSwitchResponse(
          [void Function(KillSwitchResponseBuilder)? updates]) =>
      (KillSwitchResponseBuilder()..update(updates))._build();

  _$KillSwitchResponse._(
      {required this.dbEnabled,
      required this.effectiveEnabled,
      required this.envEnabled})
      : super._();
  @override
  KillSwitchResponse rebuild(
          void Function(KillSwitchResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  KillSwitchResponseBuilder toBuilder() =>
      KillSwitchResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is KillSwitchResponse &&
        dbEnabled == other.dbEnabled &&
        effectiveEnabled == other.effectiveEnabled &&
        envEnabled == other.envEnabled;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, dbEnabled.hashCode);
    _$hash = $jc(_$hash, effectiveEnabled.hashCode);
    _$hash = $jc(_$hash, envEnabled.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'KillSwitchResponse')
          ..add('dbEnabled', dbEnabled)
          ..add('effectiveEnabled', effectiveEnabled)
          ..add('envEnabled', envEnabled))
        .toString();
  }
}

class KillSwitchResponseBuilder
    implements Builder<KillSwitchResponse, KillSwitchResponseBuilder> {
  _$KillSwitchResponse? _$v;

  bool? _dbEnabled;
  bool? get dbEnabled => _$this._dbEnabled;
  set dbEnabled(bool? dbEnabled) => _$this._dbEnabled = dbEnabled;

  bool? _effectiveEnabled;
  bool? get effectiveEnabled => _$this._effectiveEnabled;
  set effectiveEnabled(bool? effectiveEnabled) =>
      _$this._effectiveEnabled = effectiveEnabled;

  bool? _envEnabled;
  bool? get envEnabled => _$this._envEnabled;
  set envEnabled(bool? envEnabled) => _$this._envEnabled = envEnabled;

  KillSwitchResponseBuilder() {
    KillSwitchResponse._defaults(this);
  }

  KillSwitchResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _dbEnabled = $v.dbEnabled;
      _effectiveEnabled = $v.effectiveEnabled;
      _envEnabled = $v.envEnabled;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(KillSwitchResponse other) {
    _$v = other as _$KillSwitchResponse;
  }

  @override
  void update(void Function(KillSwitchResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  KillSwitchResponse build() => _build();

  _$KillSwitchResponse _build() {
    final _$result = _$v ??
        _$KillSwitchResponse._(
          dbEnabled: BuiltValueNullFieldError.checkNotNull(
              dbEnabled, r'KillSwitchResponse', 'dbEnabled'),
          effectiveEnabled: BuiltValueNullFieldError.checkNotNull(
              effectiveEnabled, r'KillSwitchResponse', 'effectiveEnabled'),
          envEnabled: BuiltValueNullFieldError.checkNotNull(
              envEnabled, r'KillSwitchResponse', 'envEnabled'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
