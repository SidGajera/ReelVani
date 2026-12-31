// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'provider_toggle_body.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ProviderToggleBody extends ProviderToggleBody {
  @override
  final bool enabled;

  factory _$ProviderToggleBody(
          [void Function(ProviderToggleBodyBuilder)? updates]) =>
      (ProviderToggleBodyBuilder()..update(updates))._build();

  _$ProviderToggleBody._({required this.enabled}) : super._();
  @override
  ProviderToggleBody rebuild(
          void Function(ProviderToggleBodyBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ProviderToggleBodyBuilder toBuilder() =>
      ProviderToggleBodyBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ProviderToggleBody && enabled == other.enabled;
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
    return (newBuiltValueToStringHelper(r'ProviderToggleBody')
          ..add('enabled', enabled))
        .toString();
  }
}

class ProviderToggleBodyBuilder
    implements Builder<ProviderToggleBody, ProviderToggleBodyBuilder> {
  _$ProviderToggleBody? _$v;

  bool? _enabled;
  bool? get enabled => _$this._enabled;
  set enabled(bool? enabled) => _$this._enabled = enabled;

  ProviderToggleBodyBuilder() {
    ProviderToggleBody._defaults(this);
  }

  ProviderToggleBodyBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _enabled = $v.enabled;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ProviderToggleBody other) {
    _$v = other as _$ProviderToggleBody;
  }

  @override
  void update(void Function(ProviderToggleBodyBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ProviderToggleBody build() => _build();

  _$ProviderToggleBody _build() {
    final _$result = _$v ??
        _$ProviderToggleBody._(
          enabled: BuiltValueNullFieldError.checkNotNull(
              enabled, r'ProviderToggleBody', 'enabled'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
