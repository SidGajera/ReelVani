// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reason_only_body.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ReasonOnlyBody extends ReasonOnlyBody {
  @override
  final String reason;

  factory _$ReasonOnlyBody([void Function(ReasonOnlyBodyBuilder)? updates]) =>
      (ReasonOnlyBodyBuilder()..update(updates))._build();

  _$ReasonOnlyBody._({required this.reason}) : super._();
  @override
  ReasonOnlyBody rebuild(void Function(ReasonOnlyBodyBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ReasonOnlyBodyBuilder toBuilder() => ReasonOnlyBodyBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ReasonOnlyBody && reason == other.reason;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, reason.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ReasonOnlyBody')
          ..add('reason', reason))
        .toString();
  }
}

class ReasonOnlyBodyBuilder
    implements Builder<ReasonOnlyBody, ReasonOnlyBodyBuilder> {
  _$ReasonOnlyBody? _$v;

  String? _reason;
  String? get reason => _$this._reason;
  set reason(String? reason) => _$this._reason = reason;

  ReasonOnlyBodyBuilder() {
    ReasonOnlyBody._defaults(this);
  }

  ReasonOnlyBodyBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _reason = $v.reason;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ReasonOnlyBody other) {
    _$v = other as _$ReasonOnlyBody;
  }

  @override
  void update(void Function(ReasonOnlyBodyBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ReasonOnlyBody build() => _build();

  _$ReasonOnlyBody _build() {
    final _$result = _$v ??
        _$ReasonOnlyBody._(
          reason: BuiltValueNullFieldError.checkNotNull(
              reason, r'ReasonOnlyBody', 'reason'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
