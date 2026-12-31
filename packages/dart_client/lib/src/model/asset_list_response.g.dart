// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'asset_list_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AssetListResponse extends AssetListResponse {
  @override
  final BuiltList<AssetListItem>? items;
  @override
  final String? nextCursor;

  factory _$AssetListResponse(
          [void Function(AssetListResponseBuilder)? updates]) =>
      (AssetListResponseBuilder()..update(updates))._build();

  _$AssetListResponse._({this.items, this.nextCursor}) : super._();
  @override
  AssetListResponse rebuild(void Function(AssetListResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AssetListResponseBuilder toBuilder() =>
      AssetListResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AssetListResponse &&
        items == other.items &&
        nextCursor == other.nextCursor;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, items.hashCode);
    _$hash = $jc(_$hash, nextCursor.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AssetListResponse')
          ..add('items', items)
          ..add('nextCursor', nextCursor))
        .toString();
  }
}

class AssetListResponseBuilder
    implements Builder<AssetListResponse, AssetListResponseBuilder> {
  _$AssetListResponse? _$v;

  ListBuilder<AssetListItem>? _items;
  ListBuilder<AssetListItem> get items =>
      _$this._items ??= ListBuilder<AssetListItem>();
  set items(ListBuilder<AssetListItem>? items) => _$this._items = items;

  String? _nextCursor;
  String? get nextCursor => _$this._nextCursor;
  set nextCursor(String? nextCursor) => _$this._nextCursor = nextCursor;

  AssetListResponseBuilder() {
    AssetListResponse._defaults(this);
  }

  AssetListResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items?.toBuilder();
      _nextCursor = $v.nextCursor;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AssetListResponse other) {
    _$v = other as _$AssetListResponse;
  }

  @override
  void update(void Function(AssetListResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AssetListResponse build() => _build();

  _$AssetListResponse _build() {
    _$AssetListResponse _$result;
    try {
      _$result = _$v ??
          _$AssetListResponse._(
            items: _items?.build(),
            nextCursor: nextCursor,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'items';
        _items?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'AssetListResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
