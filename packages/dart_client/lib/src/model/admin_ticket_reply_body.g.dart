// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_ticket_reply_body.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AdminTicketReplyBody extends AdminTicketReplyBody {
  @override
  final String body;
  @override
  final bool? isInternal;

  factory _$AdminTicketReplyBody(
          [void Function(AdminTicketReplyBodyBuilder)? updates]) =>
      (AdminTicketReplyBodyBuilder()..update(updates))._build();

  _$AdminTicketReplyBody._({required this.body, this.isInternal}) : super._();
  @override
  AdminTicketReplyBody rebuild(
          void Function(AdminTicketReplyBodyBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AdminTicketReplyBodyBuilder toBuilder() =>
      AdminTicketReplyBodyBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AdminTicketReplyBody &&
        body == other.body &&
        isInternal == other.isInternal;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, body.hashCode);
    _$hash = $jc(_$hash, isInternal.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AdminTicketReplyBody')
          ..add('body', body)
          ..add('isInternal', isInternal))
        .toString();
  }
}

class AdminTicketReplyBodyBuilder
    implements Builder<AdminTicketReplyBody, AdminTicketReplyBodyBuilder> {
  _$AdminTicketReplyBody? _$v;

  String? _body;
  String? get body => _$this._body;
  set body(String? body) => _$this._body = body;

  bool? _isInternal;
  bool? get isInternal => _$this._isInternal;
  set isInternal(bool? isInternal) => _$this._isInternal = isInternal;

  AdminTicketReplyBodyBuilder() {
    AdminTicketReplyBody._defaults(this);
  }

  AdminTicketReplyBodyBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _body = $v.body;
      _isInternal = $v.isInternal;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AdminTicketReplyBody other) {
    _$v = other as _$AdminTicketReplyBody;
  }

  @override
  void update(void Function(AdminTicketReplyBodyBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AdminTicketReplyBody build() => _build();

  _$AdminTicketReplyBody _build() {
    final _$result = _$v ??
        _$AdminTicketReplyBody._(
          body: BuiltValueNullFieldError.checkNotNull(
              body, r'AdminTicketReplyBody', 'body'),
          isInternal: isInternal,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
