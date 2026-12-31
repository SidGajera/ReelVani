// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'brand_memory_put_body.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$BrandMemoryPutBody extends BrandMemoryPutBody {
  @override
  final BuiltList<BrandMemoryItem> items;

  factory _$BrandMemoryPutBody(
          [void Function(BrandMemoryPutBodyBuilder)? updates]) =>
      (BrandMemoryPutBodyBuilder()..update(updates))._build();

  _$BrandMemoryPutBody._({required this.items}) : super._();
  @override
  BrandMemoryPutBody rebuild(
          void Function(BrandMemoryPutBodyBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  BrandMemoryPutBodyBuilder toBuilder() =>
      BrandMemoryPutBodyBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is BrandMemoryPutBody && items == other.items;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, items.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'BrandMemoryPutBody')
          ..add('items', items))
        .toString();
  }
}

class BrandMemoryPutBodyBuilder
    implements Builder<BrandMemoryPutBody, BrandMemoryPutBodyBuilder> {
  _$BrandMemoryPutBody? _$v;

  ListBuilder<BrandMemoryItem>? _items;
  ListBuilder<BrandMemoryItem> get items =>
      _$this._items ??= ListBuilder<BrandMemoryItem>();
  set items(ListBuilder<BrandMemoryItem>? items) => _$this._items = items;

  BrandMemoryPutBodyBuilder() {
    BrandMemoryPutBody._defaults(this);
  }

  BrandMemoryPutBodyBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(BrandMemoryPutBody other) {
    _$v = other as _$BrandMemoryPutBody;
  }

  @override
  void update(void Function(BrandMemoryPutBodyBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  BrandMemoryPutBody build() => _build();

  _$BrandMemoryPutBody _build() {
    _$BrandMemoryPutBody _$result;
    try {
      _$result = _$v ??
          _$BrandMemoryPutBody._(
            items: items.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'items';
        items.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'BrandMemoryPutBody', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
