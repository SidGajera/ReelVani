// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'business_summary.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$BusinessSummary extends BusinessSummary {
  @override
  final String id;
  @override
  final String name;
  @override
  final String role;

  factory _$BusinessSummary([void Function(BusinessSummaryBuilder)? updates]) =>
      (BusinessSummaryBuilder()..update(updates))._build();

  _$BusinessSummary._(
      {required this.id, required this.name, required this.role})
      : super._();
  @override
  BusinessSummary rebuild(void Function(BusinessSummaryBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  BusinessSummaryBuilder toBuilder() => BusinessSummaryBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is BusinessSummary &&
        id == other.id &&
        name == other.name &&
        role == other.role;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, role.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'BusinessSummary')
          ..add('id', id)
          ..add('name', name)
          ..add('role', role))
        .toString();
  }
}

class BusinessSummaryBuilder
    implements Builder<BusinessSummary, BusinessSummaryBuilder> {
  _$BusinessSummary? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _role;
  String? get role => _$this._role;
  set role(String? role) => _$this._role = role;

  BusinessSummaryBuilder() {
    BusinessSummary._defaults(this);
  }

  BusinessSummaryBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _name = $v.name;
      _role = $v.role;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(BusinessSummary other) {
    _$v = other as _$BusinessSummary;
  }

  @override
  void update(void Function(BusinessSummaryBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  BusinessSummary build() => _build();

  _$BusinessSummary _build() {
    final _$result = _$v ??
        _$BusinessSummary._(
          id: BuiltValueNullFieldError.checkNotNull(
              id, r'BusinessSummary', 'id'),
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'BusinessSummary', 'name'),
          role: BuiltValueNullFieldError.checkNotNull(
              role, r'BusinessSummary', 'role'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
