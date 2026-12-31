// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ticket_reply_body.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$TicketReplyBody extends TicketReplyBody {
  @override
  final String body;

  factory _$TicketReplyBody([void Function(TicketReplyBodyBuilder)? updates]) =>
      (TicketReplyBodyBuilder()..update(updates))._build();

  _$TicketReplyBody._({required this.body}) : super._();
  @override
  TicketReplyBody rebuild(void Function(TicketReplyBodyBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TicketReplyBodyBuilder toBuilder() => TicketReplyBodyBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TicketReplyBody && body == other.body;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, body.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'TicketReplyBody')..add('body', body))
        .toString();
  }
}

class TicketReplyBodyBuilder
    implements Builder<TicketReplyBody, TicketReplyBodyBuilder> {
  _$TicketReplyBody? _$v;

  String? _body;
  String? get body => _$this._body;
  set body(String? body) => _$this._body = body;

  TicketReplyBodyBuilder() {
    TicketReplyBody._defaults(this);
  }

  TicketReplyBodyBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _body = $v.body;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TicketReplyBody other) {
    _$v = other as _$TicketReplyBody;
  }

  @override
  void update(void Function(TicketReplyBodyBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TicketReplyBody build() => _build();

  _$TicketReplyBody _build() {
    final _$result = _$v ??
        _$TicketReplyBody._(
          body: BuiltValueNullFieldError.checkNotNull(
              body, r'TicketReplyBody', 'body'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
