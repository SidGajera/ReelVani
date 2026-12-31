// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ticket_detail_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$TicketDetailResponse extends TicketDetailResponse {
  @override
  final BuiltMap<String, JsonObject?> context;
  @override
  final DateTime createdAt;
  @override
  final bool customerUnread;
  @override
  final DateTime firstReplyDueAt;
  @override
  final String id;
  @override
  final BuiltList<TicketMessagePublic> messages;
  @override
  final String priority;
  @override
  final int? rating;
  @override
  final String sectionCode;
  @override
  final String status;
  @override
  final String subject;
  @override
  final DateTime updatedAt;

  factory _$TicketDetailResponse(
          [void Function(TicketDetailResponseBuilder)? updates]) =>
      (TicketDetailResponseBuilder()..update(updates))._build();

  _$TicketDetailResponse._(
      {required this.context,
      required this.createdAt,
      required this.customerUnread,
      required this.firstReplyDueAt,
      required this.id,
      required this.messages,
      required this.priority,
      this.rating,
      required this.sectionCode,
      required this.status,
      required this.subject,
      required this.updatedAt})
      : super._();
  @override
  TicketDetailResponse rebuild(
          void Function(TicketDetailResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TicketDetailResponseBuilder toBuilder() =>
      TicketDetailResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TicketDetailResponse &&
        context == other.context &&
        createdAt == other.createdAt &&
        customerUnread == other.customerUnread &&
        firstReplyDueAt == other.firstReplyDueAt &&
        id == other.id &&
        messages == other.messages &&
        priority == other.priority &&
        rating == other.rating &&
        sectionCode == other.sectionCode &&
        status == other.status &&
        subject == other.subject &&
        updatedAt == other.updatedAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, context.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, customerUnread.hashCode);
    _$hash = $jc(_$hash, firstReplyDueAt.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, messages.hashCode);
    _$hash = $jc(_$hash, priority.hashCode);
    _$hash = $jc(_$hash, rating.hashCode);
    _$hash = $jc(_$hash, sectionCode.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, subject.hashCode);
    _$hash = $jc(_$hash, updatedAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'TicketDetailResponse')
          ..add('context', context)
          ..add('createdAt', createdAt)
          ..add('customerUnread', customerUnread)
          ..add('firstReplyDueAt', firstReplyDueAt)
          ..add('id', id)
          ..add('messages', messages)
          ..add('priority', priority)
          ..add('rating', rating)
          ..add('sectionCode', sectionCode)
          ..add('status', status)
          ..add('subject', subject)
          ..add('updatedAt', updatedAt))
        .toString();
  }
}

class TicketDetailResponseBuilder
    implements Builder<TicketDetailResponse, TicketDetailResponseBuilder> {
  _$TicketDetailResponse? _$v;

  MapBuilder<String, JsonObject?>? _context;
  MapBuilder<String, JsonObject?> get context =>
      _$this._context ??= MapBuilder<String, JsonObject?>();
  set context(MapBuilder<String, JsonObject?>? context) =>
      _$this._context = context;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  bool? _customerUnread;
  bool? get customerUnread => _$this._customerUnread;
  set customerUnread(bool? customerUnread) =>
      _$this._customerUnread = customerUnread;

  DateTime? _firstReplyDueAt;
  DateTime? get firstReplyDueAt => _$this._firstReplyDueAt;
  set firstReplyDueAt(DateTime? firstReplyDueAt) =>
      _$this._firstReplyDueAt = firstReplyDueAt;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  ListBuilder<TicketMessagePublic>? _messages;
  ListBuilder<TicketMessagePublic> get messages =>
      _$this._messages ??= ListBuilder<TicketMessagePublic>();
  set messages(ListBuilder<TicketMessagePublic>? messages) =>
      _$this._messages = messages;

  String? _priority;
  String? get priority => _$this._priority;
  set priority(String? priority) => _$this._priority = priority;

  int? _rating;
  int? get rating => _$this._rating;
  set rating(int? rating) => _$this._rating = rating;

  String? _sectionCode;
  String? get sectionCode => _$this._sectionCode;
  set sectionCode(String? sectionCode) => _$this._sectionCode = sectionCode;

  String? _status;
  String? get status => _$this._status;
  set status(String? status) => _$this._status = status;

  String? _subject;
  String? get subject => _$this._subject;
  set subject(String? subject) => _$this._subject = subject;

  DateTime? _updatedAt;
  DateTime? get updatedAt => _$this._updatedAt;
  set updatedAt(DateTime? updatedAt) => _$this._updatedAt = updatedAt;

  TicketDetailResponseBuilder() {
    TicketDetailResponse._defaults(this);
  }

  TicketDetailResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _context = $v.context.toBuilder();
      _createdAt = $v.createdAt;
      _customerUnread = $v.customerUnread;
      _firstReplyDueAt = $v.firstReplyDueAt;
      _id = $v.id;
      _messages = $v.messages.toBuilder();
      _priority = $v.priority;
      _rating = $v.rating;
      _sectionCode = $v.sectionCode;
      _status = $v.status;
      _subject = $v.subject;
      _updatedAt = $v.updatedAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TicketDetailResponse other) {
    _$v = other as _$TicketDetailResponse;
  }

  @override
  void update(void Function(TicketDetailResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TicketDetailResponse build() => _build();

  _$TicketDetailResponse _build() {
    _$TicketDetailResponse _$result;
    try {
      _$result = _$v ??
          _$TicketDetailResponse._(
            context: context.build(),
            createdAt: BuiltValueNullFieldError.checkNotNull(
                createdAt, r'TicketDetailResponse', 'createdAt'),
            customerUnread: BuiltValueNullFieldError.checkNotNull(
                customerUnread, r'TicketDetailResponse', 'customerUnread'),
            firstReplyDueAt: BuiltValueNullFieldError.checkNotNull(
                firstReplyDueAt, r'TicketDetailResponse', 'firstReplyDueAt'),
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'TicketDetailResponse', 'id'),
            messages: messages.build(),
            priority: BuiltValueNullFieldError.checkNotNull(
                priority, r'TicketDetailResponse', 'priority'),
            rating: rating,
            sectionCode: BuiltValueNullFieldError.checkNotNull(
                sectionCode, r'TicketDetailResponse', 'sectionCode'),
            status: BuiltValueNullFieldError.checkNotNull(
                status, r'TicketDetailResponse', 'status'),
            subject: BuiltValueNullFieldError.checkNotNull(
                subject, r'TicketDetailResponse', 'subject'),
            updatedAt: BuiltValueNullFieldError.checkNotNull(
                updatedAt, r'TicketDetailResponse', 'updatedAt'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'context';
        context.build();

        _$failedField = 'messages';
        messages.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'TicketDetailResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
