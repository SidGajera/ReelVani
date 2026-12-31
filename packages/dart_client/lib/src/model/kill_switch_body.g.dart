// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'kill_switch_body.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$KillSwitchBody extends KillSwitchBody {
  @override
  final bool enabled;

  factory _$KillSwitchBody([void Function(KillSwitchBodyBuilder)? updates]) =>
      (KillSwitchBodyBuilder()..update(updates))._build();

  _$KillSwitchBody._({required this.enabled}) : super._();
  @override
  KillSwitchBody rebuild(void Function(KillSwitchBodyBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  KillSwitchBodyBuilder toBuilder() => KillSwitchBodyBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is KillSwitchBody && enabled == other.enabled;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, enabled.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'KillSwitchBody')
          ..add('enabled', enabled))
        .toString();
  }
}

class KillSwitchBodyBuilder
    implements Builder<KillSwitchBody, KillSwitchBodyBuilder> {
  _$KillSwitchBody? _$v;

  bool? _enabled;
  bool? get enabled => _$this._enabled;
  set enabled(bool? enabled) => _$this._enabled = enabled;

  KillSwitchBodyBuilder() {
    KillSwitchBody._defaults(this);
  }

  KillSwitchBodyBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _enabled = $v.enabled;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(KillSwitchBody other) {
    _$v = other as _$KillSwitchBody;
  }

  @override
  void update(void Function(KillSwitchBodyBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  KillSwitchBody build() => _build();

  _$KillSwitchBody _build() {
    final _$result = _$v ??
        _$KillSwitchBody._(
          enabled: BuiltValueNullFieldError.checkNotNull(
              enabled, r'KillSwitchBody', 'enabled'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
