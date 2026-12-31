// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'plan_change_body.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PlanChangeBody extends PlanChangeBody {
  @override
  final String planCode;
  @override
  final String reason;

  factory _$PlanChangeBody([void Function(PlanChangeBodyBuilder)? updates]) =>
      (PlanChangeBodyBuilder()..update(updates))._build();

  _$PlanChangeBody._({required this.planCode, required this.reason})
      : super._();
  @override
  PlanChangeBody rebuild(void Function(PlanChangeBodyBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PlanChangeBodyBuilder toBuilder() => PlanChangeBodyBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PlanChangeBody &&
        planCode == other.planCode &&
        reason == other.reason;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, planCode.hashCode);
    _$hash = $jc(_$hash, reason.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PlanChangeBody')
          ..add('planCode', planCode)
          ..add('reason', reason))
        .toString();
  }
}

class PlanChangeBodyBuilder
    implements Builder<PlanChangeBody, PlanChangeBodyBuilder> {
  _$PlanChangeBody? _$v;

  String? _planCode;
  String? get planCode => _$this._planCode;
  set planCode(String? planCode) => _$this._planCode = planCode;

  String? _reason;
  String? get reason => _$this._reason;
  set reason(String? reason) => _$this._reason = reason;

  PlanChangeBodyBuilder() {
    PlanChangeBody._defaults(this);
  }

  PlanChangeBodyBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _planCode = $v.planCode;
      _reason = $v.reason;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PlanChangeBody other) {
    _$v = other as _$PlanChangeBody;
  }

  @override
  void update(void Function(PlanChangeBodyBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PlanChangeBody build() => _build();

  _$PlanChangeBody _build() {
    final _$result = _$v ??
        _$PlanChangeBody._(
          planCode: BuiltValueNullFieldError.checkNotNull(
              planCode, r'PlanChangeBody', 'planCode'),
          reason: BuiltValueNullFieldError.checkNotNull(
              reason, r'PlanChangeBody', 'reason'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
