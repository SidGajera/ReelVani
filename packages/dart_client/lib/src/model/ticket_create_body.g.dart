// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ticket_create_body.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const TicketCreateBodyPriorityEnum _$ticketCreateBodyPriorityEnum_low =
    const TicketCreateBodyPriorityEnum._('low');
const TicketCreateBodyPriorityEnum _$ticketCreateBodyPriorityEnum_normal =
    const TicketCreateBodyPriorityEnum._('normal');
const TicketCreateBodyPriorityEnum _$ticketCreateBodyPriorityEnum_high =
    const TicketCreateBodyPriorityEnum._('high');
const TicketCreateBodyPriorityEnum _$ticketCreateBodyPriorityEnum_urgent =
    const TicketCreateBodyPriorityEnum._('urgent');

TicketCreateBodyPriorityEnum _$ticketCreateBodyPriorityEnumValueOf(
    String name) {
  switch (name) {
    case 'low':
      return _$ticketCreateBodyPriorityEnum_low;
    case 'normal':
      return _$ticketCreateBodyPriorityEnum_normal;
    case 'high':
      return _$ticketCreateBodyPriorityEnum_high;
    case 'urgent':
      return _$ticketCreateBodyPriorityEnum_urgent;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<TicketCreateBodyPriorityEnum>
    _$ticketCreateBodyPriorityEnumValues =
    BuiltSet<TicketCreateBodyPriorityEnum>(const <TicketCreateBodyPriorityEnum>[
  _$ticketCreateBodyPriorityEnum_low,
  _$ticketCreateBodyPriorityEnum_normal,
  _$ticketCreateBodyPriorityEnum_high,
  _$ticketCreateBodyPriorityEnum_urgent,
]);

Serializer<TicketCreateBodyPriorityEnum>
    _$ticketCreateBodyPriorityEnumSerializer =
    _$TicketCreateBodyPriorityEnumSerializer();

class _$TicketCreateBodyPriorityEnumSerializer
    implements PrimitiveSerializer<TicketCreateBodyPriorityEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'low': 'low',
    'normal': 'normal',
    'high': 'high',
    'urgent': 'urgent',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'low': 'low',
    'normal': 'normal',
    'high': 'high',
    'urgent': 'urgent',
  };

  @override
  final Iterable<Type> types = const <Type>[TicketCreateBodyPriorityEnum];
  @override
  final String wireName = 'TicketCreateBodyPriorityEnum';

  @override
  Object serialize(Serializers serializers, TicketCreateBodyPriorityEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  TicketCreateBodyPriorityEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      TicketCreateBodyPriorityEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$TicketCreateBody extends TicketCreateBody {
  @override
  final String? businessId;
  @override
  final TicketContextMeta? context;
  @override
  final String message;
  @override
  final TicketCreateBodyPriorityEnum? priority;
  @override
  final String sectionCode;
  @override
  final String subject;
  @override
  final bool? whatsappNotifyAllowed;

  factory _$TicketCreateBody(
          [void Function(TicketCreateBodyBuilder)? updates]) =>
      (TicketCreateBodyBuilder()..update(updates))._build();

  _$TicketCreateBody._(
      {this.businessId,
      this.context,
      required this.message,
      this.priority,
      required this.sectionCode,
      required this.subject,
      this.whatsappNotifyAllowed})
      : super._();
  @override
  TicketCreateBody rebuild(void Function(TicketCreateBodyBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TicketCreateBodyBuilder toBuilder() =>
      TicketCreateBodyBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TicketCreateBody &&
        businessId == other.businessId &&
        context == other.context &&
        message == other.message &&
        priority == other.priority &&
        sectionCode == other.sectionCode &&
        subject == other.subject &&
        whatsappNotifyAllowed == other.whatsappNotifyAllowed;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, businessId.hashCode);
    _$hash = $jc(_$hash, context.hashCode);
    _$hash = $jc(_$hash, message.hashCode);
    _$hash = $jc(_$hash, priority.hashCode);
    _$hash = $jc(_$hash, sectionCode.hashCode);
    _$hash = $jc(_$hash, subject.hashCode);
    _$hash = $jc(_$hash, whatsappNotifyAllowed.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'TicketCreateBody')
          ..add('businessId', businessId)
          ..add('context', context)
          ..add('message', message)
          ..add('priority', priority)
          ..add('sectionCode', sectionCode)
          ..add('subject', subject)
          ..add('whatsappNotifyAllowed', whatsappNotifyAllowed))
        .toString();
  }
}

class TicketCreateBodyBuilder
    implements Builder<TicketCreateBody, TicketCreateBodyBuilder> {
  _$TicketCreateBody? _$v;

  String? _businessId;
  String? get businessId => _$this._businessId;
  set businessId(String? businessId) => _$this._businessId = businessId;

  TicketContextMetaBuilder? _context;
  TicketContextMetaBuilder get context =>
      _$this._context ??= TicketContextMetaBuilder();
  set context(TicketContextMetaBuilder? context) => _$this._context = context;

  String? _message;
  String? get message => _$this._message;
  set message(String? message) => _$this._message = message;

  TicketCreateBodyPriorityEnum? _priority;
  TicketCreateBodyPriorityEnum? get priority => _$this._priority;
  set priority(TicketCreateBodyPriorityEnum? priority) =>
      _$this._priority = priority;

  String? _sectionCode;
  String? get sectionCode => _$this._sectionCode;
  set sectionCode(String? sectionCode) => _$this._sectionCode = sectionCode;

  String? _subject;
  String? get subject => _$this._subject;
  set subject(String? subject) => _$this._subject = subject;

  bool? _whatsappNotifyAllowed;
  bool? get whatsappNotifyAllowed => _$this._whatsappNotifyAllowed;
  set whatsappNotifyAllowed(bool? whatsappNotifyAllowed) =>
      _$this._whatsappNotifyAllowed = whatsappNotifyAllowed;

  TicketCreateBodyBuilder() {
    TicketCreateBody._defaults(this);
  }

  TicketCreateBodyBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _businessId = $v.businessId;
      _context = $v.context?.toBuilder();
      _message = $v.message;
      _priority = $v.priority;
      _sectionCode = $v.sectionCode;
      _subject = $v.subject;
      _whatsappNotifyAllowed = $v.whatsappNotifyAllowed;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TicketCreateBody other) {
    _$v = other as _$TicketCreateBody;
  }

  @override
  void update(void Function(TicketCreateBodyBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TicketCreateBody build() => _build();

  _$TicketCreateBody _build() {
    _$TicketCreateBody _$result;
    try {
      _$result = _$v ??
          _$TicketCreateBody._(
            businessId: businessId,
            context: _context?.build(),
            message: BuiltValueNullFieldError.checkNotNull(
                message, r'TicketCreateBody', 'message'),
            priority: priority,
            sectionCode: BuiltValueNullFieldError.checkNotNull(
                sectionCode, r'TicketCreateBody', 'sectionCode'),
            subject: BuiltValueNullFieldError.checkNotNull(
                subject, r'TicketCreateBody', 'subject'),
            whatsappNotifyAllowed: whatsappNotifyAllowed,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'context';
        _context?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'TicketCreateBody', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
