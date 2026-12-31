// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'plans_list_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PlansListResponse extends PlansListResponse {
  @override
  final bool billingEnabled;
  @override
  final BuiltList<PlanItemResponse> items;

  factory _$PlansListResponse(
          [void Function(PlansListResponseBuilder)? updates]) =>
      (PlansListResponseBuilder()..update(updates))._build();

  _$PlansListResponse._({required this.billingEnabled, required this.items})
      : super._();
  @override
  PlansListResponse rebuild(void Function(PlansListResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PlansListResponseBuilder toBuilder() =>
      PlansListResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PlansListResponse &&
        billingEnabled == other.billingEnabled &&
        items == other.items;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, billingEnabled.hashCode);
    _$hash = $jc(_$hash, items.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PlansListResponse')
          ..add('billingEnabled', billingEnabled)
          ..add('items', items))
        .toString();
  }
}

class PlansListResponseBuilder
    implements Builder<PlansListResponse, PlansListResponseBuilder> {
  _$PlansListResponse? _$v;

  bool? _billingEnabled;
  bool? get billingEnabled => _$this._billingEnabled;
  set billingEnabled(bool? billingEnabled) =>
      _$this._billingEnabled = billingEnabled;

  ListBuilder<PlanItemResponse>? _items;
  ListBuilder<PlanItemResponse> get items =>
      _$this._items ??= ListBuilder<PlanItemResponse>();
  set items(ListBuilder<PlanItemResponse>? items) => _$this._items = items;

  PlansListResponseBuilder() {
    PlansListResponse._defaults(this);
  }

  PlansListResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _billingEnabled = $v.billingEnabled;
      _items = $v.items.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PlansListResponse other) {
    _$v = other as _$PlansListResponse;
  }

  @override
  void update(void Function(PlansListResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PlansListResponse build() => _build();

  _$PlansListResponse _build() {
    _$PlansListResponse _$result;
    try {
      _$result = _$v ??
          _$PlansListResponse._(
            billingEnabled: BuiltValueNullFieldError.checkNotNull(
                billingEnabled, r'PlansListResponse', 'billingEnabled'),
            items: items.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'items';
        items.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'PlansListResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
