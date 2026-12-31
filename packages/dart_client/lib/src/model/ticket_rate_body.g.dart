// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ticket_rate_body.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$TicketRateBody extends TicketRateBody {
  @override
  final String? comment;
  @override
  final int rating;

  factory _$TicketRateBody([void Function(TicketRateBodyBuilder)? updates]) =>
      (TicketRateBodyBuilder()..update(updates))._build();

  _$TicketRateBody._({this.comment, required this.rating}) : super._();
  @override
  TicketRateBody rebuild(void Function(TicketRateBodyBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TicketRateBodyBuilder toBuilder() => TicketRateBodyBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TicketRateBody &&
        comment == other.comment &&
        rating == other.rating;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, comment.hashCode);
    _$hash = $jc(_$hash, rating.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'TicketRateBody')
          ..add('comment', comment)
          ..add('rating', rating))
        .toString();
  }
}

class TicketRateBodyBuilder
    implements Builder<TicketRateBody, TicketRateBodyBuilder> {
  _$TicketRateBody? _$v;

  String? _comment;
  String? get comment => _$this._comment;
  set comment(String? comment) => _$this._comment = comment;

  int? _rating;
  int? get rating => _$this._rating;
  set rating(int? rating) => _$this._rating = rating;

  TicketRateBodyBuilder() {
    TicketRateBody._defaults(this);
  }

  TicketRateBodyBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _comment = $v.comment;
      _rating = $v.rating;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TicketRateBody other) {
    _$v = other as _$TicketRateBody;
  }

  @override
  void update(void Function(TicketRateBodyBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TicketRateBody build() => _build();

  _$TicketRateBody _build() {
    final _$result = _$v ??
        _$TicketRateBody._(
          comment: comment,
          rating: BuiltValueNullFieldError.checkNotNull(
              rating, r'TicketRateBody', 'rating'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
