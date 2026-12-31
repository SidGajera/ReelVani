// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'brand_memory_list_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$BrandMemoryListResponse extends BrandMemoryListResponse {
  @override
  final String businessId;
  @override
  final BuiltList<BrandMemoryItem>? items;

  factory _$BrandMemoryListResponse(
          [void Function(BrandMemoryListResponseBuilder)? updates]) =>
      (BrandMemoryListResponseBuilder()..update(updates))._build();

  _$BrandMemoryListResponse._({required this.businessId, this.items})
      : super._();
  @override
  BrandMemoryListResponse rebuild(
          void Function(BrandMemoryListResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  BrandMemoryListResponseBuilder toBuilder() =>
      BrandMemoryListResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is BrandMemoryListResponse &&
        businessId == other.businessId &&
        items == other.items;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, businessId.hashCode);
    _$hash = $jc(_$hash, items.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'BrandMemoryListResponse')
          ..add('businessId', businessId)
          ..add('items', items))
        .toString();
  }
}

class BrandMemoryListResponseBuilder
    implements
        Builder<BrandMemoryListResponse, BrandMemoryListResponseBuilder> {
  _$BrandMemoryListResponse? _$v;

  String? _businessId;
  String? get businessId => _$this._businessId;
  set businessId(String? businessId) => _$this._businessId = businessId;

  ListBuilder<BrandMemoryItem>? _items;
  ListBuilder<BrandMemoryItem> get items =>
      _$this._items ??= ListBuilder<BrandMemoryItem>();
  set items(ListBuilder<BrandMemoryItem>? items) => _$this._items = items;

  BrandMemoryListResponseBuilder() {
    BrandMemoryListResponse._defaults(this);
  }

  BrandMemoryListResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _businessId = $v.businessId;
      _items = $v.items?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(BrandMemoryListResponse other) {
    _$v = other as _$BrandMemoryListResponse;
  }

  @override
  void update(void Function(BrandMemoryListResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  BrandMemoryListResponse build() => _build();

  _$BrandMemoryListResponse _build() {
    _$BrandMemoryListResponse _$result;
    try {
      _$result = _$v ??
          _$BrandMemoryListResponse._(
            businessId: BuiltValueNullFieldError.checkNotNull(
                businessId, r'BrandMemoryListResponse', 'businessId'),
            items: _items?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'items';
        _items?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'BrandMemoryListResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
