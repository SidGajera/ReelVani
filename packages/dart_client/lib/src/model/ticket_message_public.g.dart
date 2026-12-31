// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ticket_message_public.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$TicketMessagePublic extends TicketMessagePublic {
  @override
  final String body;
  @override
  final DateTime createdAt;
  @override
  final String id;
  @override
  final String senderType;

  factory _$TicketMessagePublic(
          [void Function(TicketMessagePublicBuilder)? updates]) =>
      (TicketMessagePublicBuilder()..update(updates))._build();

  _$TicketMessagePublic._(
      {required this.body,
      required this.createdAt,
      required this.id,
      required this.senderType})
      : super._();
  @override
  TicketMessagePublic rebuild(
          void Function(TicketMessagePublicBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TicketMessagePublicBuilder toBuilder() =>
      TicketMessagePublicBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TicketMessagePublic &&
        body == other.body &&
        createdAt == other.createdAt &&
        id == other.id &&
        senderType == other.senderType;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, body.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, senderType.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'TicketMessagePublic')
          ..add('body', body)
          ..add('createdAt', createdAt)
          ..add('id', id)
          ..add('senderType', senderType))
        .toString();
  }
}

class TicketMessagePublicBuilder
    implements Builder<TicketMessagePublic, TicketMessagePublicBuilder> {
  _$TicketMessagePublic? _$v;

  String? _body;
  String? get body => _$this._body;
  set body(String? body) => _$this._body = body;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _senderType;
  String? get senderType => _$this._senderType;
  set senderType(String? senderType) => _$this._senderType = senderType;

  TicketMessagePublicBuilder() {
    TicketMessagePublic._defaults(this);
  }

  TicketMessagePublicBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _body = $v.body;
      _createdAt = $v.createdAt;
      _id = $v.id;
      _senderType = $v.senderType;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TicketMessagePublic other) {
    _$v = other as _$TicketMessagePublic;
  }

  @override
  void update(void Function(TicketMessagePublicBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TicketMessagePublic build() => _build();

  _$TicketMessagePublic _build() {
    final _$result = _$v ??
        _$TicketMessagePublic._(
          body: BuiltValueNullFieldError.checkNotNull(
              body, r'TicketMessagePublic', 'body'),
          createdAt: BuiltValueNullFieldError.checkNotNull(
              createdAt, r'TicketMessagePublic', 'createdAt'),
          id: BuiltValueNullFieldError.checkNotNull(
              id, r'TicketMessagePublic', 'id'),
          senderType: BuiltValueNullFieldError.checkNotNull(
              senderType, r'TicketMessagePublic', 'senderType'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
