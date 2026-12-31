// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'delete_account_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const DeleteAccountResponseStatusEnum
    _$deleteAccountResponseStatusEnum_scheduled =
    const DeleteAccountResponseStatusEnum._('scheduled');

DeleteAccountResponseStatusEnum _$deleteAccountResponseStatusEnumValueOf(
    String name) {
  switch (name) {
    case 'scheduled':
      return _$deleteAccountResponseStatusEnum_scheduled;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<DeleteAccountResponseStatusEnum>
    _$deleteAccountResponseStatusEnumValues = BuiltSet<
        DeleteAccountResponseStatusEnum>(const <DeleteAccountResponseStatusEnum>[
  _$deleteAccountResponseStatusEnum_scheduled,
]);

Serializer<DeleteAccountResponseStatusEnum>
    _$deleteAccountResponseStatusEnumSerializer =
    _$DeleteAccountResponseStatusEnumSerializer();

class _$DeleteAccountResponseStatusEnumSerializer
    implements PrimitiveSerializer<DeleteAccountResponseStatusEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'scheduled': 'scheduled',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'scheduled': 'scheduled',
  };

  @override
  final Iterable<Type> types = const <Type>[DeleteAccountResponseStatusEnum];
  @override
  final String wireName = 'DeleteAccountResponseStatusEnum';

  @override
  Object serialize(
          Serializers serializers, DeleteAccountResponseStatusEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  DeleteAccountResponseStatusEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      DeleteAccountResponseStatusEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$DeleteAccountResponse extends DeleteAccountResponse {
  @override
  final DateTime deletionScheduledFor;
  @override
  final int revokedSessions;
  @override
  final DeleteAccountResponseStatusEnum? status;

  factory _$DeleteAccountResponse(
          [void Function(DeleteAccountResponseBuilder)? updates]) =>
      (DeleteAccountResponseBuilder()..update(updates))._build();

  _$DeleteAccountResponse._(
      {required this.deletionScheduledFor,
      required this.revokedSessions,
      this.status})
      : super._();
  @override
  DeleteAccountResponse rebuild(
          void Function(DeleteAccountResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  DeleteAccountResponseBuilder toBuilder() =>
      DeleteAccountResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is DeleteAccountResponse &&
        deletionScheduledFor == other.deletionScheduledFor &&
        revokedSessions == other.revokedSessions &&
        status == other.status;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, deletionScheduledFor.hashCode);
    _$hash = $jc(_$hash, revokedSessions.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'DeleteAccountResponse')
          ..add('deletionScheduledFor', deletionScheduledFor)
          ..add('revokedSessions', revokedSessions)
          ..add('status', status))
        .toString();
  }
}

class DeleteAccountResponseBuilder
    implements Builder<DeleteAccountResponse, DeleteAccountResponseBuilder> {
  _$DeleteAccountResponse? _$v;

  DateTime? _deletionScheduledFor;
  DateTime? get deletionScheduledFor => _$this._deletionScheduledFor;
  set deletionScheduledFor(DateTime? deletionScheduledFor) =>
      _$this._deletionScheduledFor = deletionScheduledFor;

  int? _revokedSessions;
  int? get revokedSessions => _$this._revokedSessions;
  set revokedSessions(int? revokedSessions) =>
      _$this._revokedSessions = revokedSessions;

  DeleteAccountResponseStatusEnum? _status;
  DeleteAccountResponseStatusEnum? get status => _$this._status;
  set status(DeleteAccountResponseStatusEnum? status) =>
      _$this._status = status;

  DeleteAccountResponseBuilder() {
    DeleteAccountResponse._defaults(this);
  }

  DeleteAccountResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _deletionScheduledFor = $v.deletionScheduledFor;
      _revokedSessions = $v.revokedSessions;
      _status = $v.status;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(DeleteAccountResponse other) {
    _$v = other as _$DeleteAccountResponse;
  }

  @override
  void update(void Function(DeleteAccountResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  DeleteAccountResponse build() => _build();

  _$DeleteAccountResponse _build() {
    final _$result = _$v ??
        _$DeleteAccountResponse._(
          deletionScheduledFor: BuiltValueNullFieldError.checkNotNull(
              deletionScheduledFor,
              r'DeleteAccountResponse',
              'deletionScheduledFor'),
          revokedSessions: BuiltValueNullFieldError.checkNotNull(
              revokedSessions, r'DeleteAccountResponse', 'revokedSessions'),
          status: status,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
