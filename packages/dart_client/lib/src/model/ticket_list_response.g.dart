// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ticket_list_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$TicketListResponse extends TicketListResponse {
  @override
  final BuiltList<TicketSummaryResponse> items;

  factory _$TicketListResponse(
          [void Function(TicketListResponseBuilder)? updates]) =>
      (TicketListResponseBuilder()..update(updates))._build();

  _$TicketListResponse._({required this.items}) : super._();
  @override
  TicketListResponse rebuild(
          void Function(TicketListResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TicketListResponseBuilder toBuilder() =>
      TicketListResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TicketListResponse && items == other.items;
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
    return (newBuiltValueToStringHelper(r'TicketListResponse')
          ..add('items', items))
        .toString();
  }
}

class TicketListResponseBuilder
    implements Builder<TicketListResponse, TicketListResponseBuilder> {
  _$TicketListResponse? _$v;

  ListBuilder<TicketSummaryResponse>? _items;
  ListBuilder<TicketSummaryResponse> get items =>
      _$this._items ??= ListBuilder<TicketSummaryResponse>();
  set items(ListBuilder<TicketSummaryResponse>? items) => _$this._items = items;

  TicketListResponseBuilder() {
    TicketListResponse._defaults(this);
  }

  TicketListResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TicketListResponse other) {
    _$v = other as _$TicketListResponse;
  }

  @override
  void update(void Function(TicketListResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TicketListResponse build() => _build();

  _$TicketListResponse _build() {
    _$TicketListResponse _$result;
    try {
      _$result = _$v ??
          _$TicketListResponse._(
            items: items.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'items';
        items.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'TicketListResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
