// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ticket_sections_list_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$TicketSectionsListResponse extends TicketSectionsListResponse {
  @override
  final BuiltList<TicketSectionResponse> items;

  factory _$TicketSectionsListResponse(
          [void Function(TicketSectionsListResponseBuilder)? updates]) =>
      (TicketSectionsListResponseBuilder()..update(updates))._build();

  _$TicketSectionsListResponse._({required this.items}) : super._();
  @override
  TicketSectionsListResponse rebuild(
          void Function(TicketSectionsListResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TicketSectionsListResponseBuilder toBuilder() =>
      TicketSectionsListResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TicketSectionsListResponse && items == other.items;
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
    return (newBuiltValueToStringHelper(r'TicketSectionsListResponse')
          ..add('items', items))
        .toString();
  }
}

class TicketSectionsListResponseBuilder
    implements
        Builder<TicketSectionsListResponse, TicketSectionsListResponseBuilder> {
  _$TicketSectionsListResponse? _$v;

  ListBuilder<TicketSectionResponse>? _items;
  ListBuilder<TicketSectionResponse> get items =>
      _$this._items ??= ListBuilder<TicketSectionResponse>();
  set items(ListBuilder<TicketSectionResponse>? items) => _$this._items = items;

  TicketSectionsListResponseBuilder() {
    TicketSectionsListResponse._defaults(this);
  }

  TicketSectionsListResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TicketSectionsListResponse other) {
    _$v = other as _$TicketSectionsListResponse;
  }

  @override
  void update(void Function(TicketSectionsListResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TicketSectionsListResponse build() => _build();

  _$TicketSectionsListResponse _build() {
    _$TicketSectionsListResponse _$result;
    try {
      _$result = _$v ??
          _$TicketSectionsListResponse._(
            items: items.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'items';
        items.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'TicketSectionsListResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
