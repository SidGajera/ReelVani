// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sessions_list_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SessionsListResponse extends SessionsListResponse {
  @override
  final BuiltList<SessionItem> items;
  @override
  final String? nextCursor;

  factory _$SessionsListResponse(
          [void Function(SessionsListResponseBuilder)? updates]) =>
      (SessionsListResponseBuilder()..update(updates))._build();

  _$SessionsListResponse._({required this.items, this.nextCursor}) : super._();
  @override
  SessionsListResponse rebuild(
          void Function(SessionsListResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SessionsListResponseBuilder toBuilder() =>
      SessionsListResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SessionsListResponse &&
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
    return (newBuiltValueToStringHelper(r'SessionsListResponse')
          ..add('items', items)
          ..add('nextCursor', nextCursor))
        .toString();
  }
}

class SessionsListResponseBuilder
    implements Builder<SessionsListResponse, SessionsListResponseBuilder> {
  _$SessionsListResponse? _$v;

  ListBuilder<SessionItem>? _items;
  ListBuilder<SessionItem> get items =>
      _$this._items ??= ListBuilder<SessionItem>();
  set items(ListBuilder<SessionItem>? items) => _$this._items = items;

  String? _nextCursor;
  String? get nextCursor => _$this._nextCursor;
  set nextCursor(String? nextCursor) => _$this._nextCursor = nextCursor;

  SessionsListResponseBuilder() {
    SessionsListResponse._defaults(this);
  }

  SessionsListResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items.toBuilder();
      _nextCursor = $v.nextCursor;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SessionsListResponse other) {
    _$v = other as _$SessionsListResponse;
  }

  @override
  void update(void Function(SessionsListResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SessionsListResponse build() => _build();

  _$SessionsListResponse _build() {
    _$SessionsListResponse _$result;
    try {
      _$result = _$v ??
          _$SessionsListResponse._(
            items: items.build(),
            nextCursor: nextCursor,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'items';
        items.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'SessionsListResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
