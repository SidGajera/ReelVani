// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reason_toggle_body.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ReasonToggleBody extends ReasonToggleBody {
  @override
  final bool enabled;
  @override
  final String? reason;

  factory _$ReasonToggleBody(
          [void Function(ReasonToggleBodyBuilder)? updates]) =>
      (ReasonToggleBodyBuilder()..update(updates))._build();

  _$ReasonToggleBody._({required this.enabled, this.reason}) : super._();
  @override
  ReasonToggleBody rebuild(void Function(ReasonToggleBodyBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ReasonToggleBodyBuilder toBuilder() =>
      ReasonToggleBodyBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ReasonToggleBody &&
        enabled == other.enabled &&
        reason == other.reason;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, enabled.hashCode);
    _$hash = $jc(_$hash, reason.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ReasonToggleBody')
          ..add('enabled', enabled)
          ..add('reason', reason))
        .toString();
  }
}

class ReasonToggleBodyBuilder
    implements Builder<ReasonToggleBody, ReasonToggleBodyBuilder> {
  _$ReasonToggleBody? _$v;

  bool? _enabled;
  bool? get enabled => _$this._enabled;
  set enabled(bool? enabled) => _$this._enabled = enabled;

  String? _reason;
  String? get reason => _$this._reason;
  set reason(String? reason) => _$this._reason = reason;

  ReasonToggleBodyBuilder() {
    ReasonToggleBody._defaults(this);
  }

  ReasonToggleBodyBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _enabled = $v.enabled;
      _reason = $v.reason;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ReasonToggleBody other) {
    _$v = other as _$ReasonToggleBody;
  }

  @override
  void update(void Function(ReasonToggleBodyBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ReasonToggleBody build() => _build();

  _$ReasonToggleBody _build() {
    final _$result = _$v ??
        _$ReasonToggleBody._(
          enabled: BuiltValueNullFieldError.checkNotNull(
              enabled, r'ReasonToggleBody', 'enabled'),
          reason: reason,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
