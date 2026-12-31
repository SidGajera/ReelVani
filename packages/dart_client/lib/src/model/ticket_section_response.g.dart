// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ticket_section_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$TicketSectionResponse extends TicketSectionResponse {
  @override
  final String code;
  @override
  final int firstReplyGoalMinutes;
  @override
  final String label;

  factory _$TicketSectionResponse(
          [void Function(TicketSectionResponseBuilder)? updates]) =>
      (TicketSectionResponseBuilder()..update(updates))._build();

  _$TicketSectionResponse._(
      {required this.code,
      required this.firstReplyGoalMinutes,
      required this.label})
      : super._();
  @override
  TicketSectionResponse rebuild(
          void Function(TicketSectionResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TicketSectionResponseBuilder toBuilder() =>
      TicketSectionResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TicketSectionResponse &&
        code == other.code &&
        firstReplyGoalMinutes == other.firstReplyGoalMinutes &&
        label == other.label;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, code.hashCode);
    _$hash = $jc(_$hash, firstReplyGoalMinutes.hashCode);
    _$hash = $jc(_$hash, label.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'TicketSectionResponse')
          ..add('code', code)
          ..add('firstReplyGoalMinutes', firstReplyGoalMinutes)
          ..add('label', label))
        .toString();
  }
}

class TicketSectionResponseBuilder
    implements Builder<TicketSectionResponse, TicketSectionResponseBuilder> {
  _$TicketSectionResponse? _$v;

  String? _code;
  String? get code => _$this._code;
  set code(String? code) => _$this._code = code;

  int? _firstReplyGoalMinutes;
  int? get firstReplyGoalMinutes => _$this._firstReplyGoalMinutes;
  set firstReplyGoalMinutes(int? firstReplyGoalMinutes) =>
      _$this._firstReplyGoalMinutes = firstReplyGoalMinutes;

  String? _label;
  String? get label => _$this._label;
  set label(String? label) => _$this._label = label;

  TicketSectionResponseBuilder() {
    TicketSectionResponse._defaults(this);
  }

  TicketSectionResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _code = $v.code;
      _firstReplyGoalMinutes = $v.firstReplyGoalMinutes;
      _label = $v.label;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TicketSectionResponse other) {
    _$v = other as _$TicketSectionResponse;
  }

  @override
  void update(void Function(TicketSectionResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TicketSectionResponse build() => _build();

  _$TicketSectionResponse _build() {
    final _$result = _$v ??
        _$TicketSectionResponse._(
          code: BuiltValueNullFieldError.checkNotNull(
              code, r'TicketSectionResponse', 'code'),
          firstReplyGoalMinutes: BuiltValueNullFieldError.checkNotNull(
              firstReplyGoalMinutes,
              r'TicketSectionResponse',
              'firstReplyGoalMinutes'),
          label: BuiltValueNullFieldError.checkNotNull(
              label, r'TicketSectionResponse', 'label'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
