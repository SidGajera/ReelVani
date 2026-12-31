// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'business_list_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$BusinessListResponse extends BusinessListResponse {
  @override
  final BuiltList<BusinessResponse>? items;

  factory _$BusinessListResponse(
          [void Function(BusinessListResponseBuilder)? updates]) =>
      (BusinessListResponseBuilder()..update(updates))._build();

  _$BusinessListResponse._({this.items}) : super._();
  @override
  BusinessListResponse rebuild(
          void Function(BusinessListResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  BusinessListResponseBuilder toBuilder() =>
      BusinessListResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is BusinessListResponse && items == other.items;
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
    return (newBuiltValueToStringHelper(r'BusinessListResponse')
          ..add('items', items))
        .toString();
  }
}

class BusinessListResponseBuilder
    implements Builder<BusinessListResponse, BusinessListResponseBuilder> {
  _$BusinessListResponse? _$v;

  ListBuilder<BusinessResponse>? _items;
  ListBuilder<BusinessResponse> get items =>
      _$this._items ??= ListBuilder<BusinessResponse>();
  set items(ListBuilder<BusinessResponse>? items) => _$this._items = items;

  BusinessListResponseBuilder() {
    BusinessListResponse._defaults(this);
  }

  BusinessListResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(BusinessListResponse other) {
    _$v = other as _$BusinessListResponse;
  }

  @override
  void update(void Function(BusinessListResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  BusinessListResponse build() => _build();

  _$BusinessListResponse _build() {
    _$BusinessListResponse _$result;
    try {
      _$result = _$v ??
          _$BusinessListResponse._(
            items: _items?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'items';
        _items?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'BusinessListResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
