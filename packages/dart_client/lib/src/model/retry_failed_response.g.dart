// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'retry_failed_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const RetryFailedResponseStateEnum _$retryFailedResponseStateEnum_queued =
    const RetryFailedResponseStateEnum._('queued');
const RetryFailedResponseStateEnum _$retryFailedResponseStateEnum_running =
    const RetryFailedResponseStateEnum._('running');
const RetryFailedResponseStateEnum _$retryFailedResponseStateEnum_partial =
    const RetryFailedResponseStateEnum._('partial');
const RetryFailedResponseStateEnum _$retryFailedResponseStateEnum_done =
    const RetryFailedResponseStateEnum._('done');
const RetryFailedResponseStateEnum _$retryFailedResponseStateEnum_failed =
    const RetryFailedResponseStateEnum._('failed');
const RetryFailedResponseStateEnum _$retryFailedResponseStateEnum_cancelled =
    const RetryFailedResponseStateEnum._('cancelled');

RetryFailedResponseStateEnum _$retryFailedResponseStateEnumValueOf(
    String name) {
  switch (name) {
    case 'queued':
      return _$retryFailedResponseStateEnum_queued;
    case 'running':
      return _$retryFailedResponseStateEnum_running;
    case 'partial':
      return _$retryFailedResponseStateEnum_partial;
    case 'done':
      return _$retryFailedResponseStateEnum_done;
    case 'failed':
      return _$retryFailedResponseStateEnum_failed;
    case 'cancelled':
      return _$retryFailedResponseStateEnum_cancelled;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<RetryFailedResponseStateEnum>
    _$retryFailedResponseStateEnumValues =
    BuiltSet<RetryFailedResponseStateEnum>(const <RetryFailedResponseStateEnum>[
  _$retryFailedResponseStateEnum_queued,
  _$retryFailedResponseStateEnum_running,
  _$retryFailedResponseStateEnum_partial,
  _$retryFailedResponseStateEnum_done,
  _$retryFailedResponseStateEnum_failed,
  _$retryFailedResponseStateEnum_cancelled,
]);

Serializer<RetryFailedResponseStateEnum>
    _$retryFailedResponseStateEnumSerializer =
    _$RetryFailedResponseStateEnumSerializer();

class _$RetryFailedResponseStateEnumSerializer
    implements PrimitiveSerializer<RetryFailedResponseStateEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'queued': 'queued',
    'running': 'running',
    'partial': 'partial',
    'done': 'done',
    'failed': 'failed',
    'cancelled': 'cancelled',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'queued': 'queued',
    'running': 'running',
    'partial': 'partial',
    'done': 'done',
    'failed': 'failed',
    'cancelled': 'cancelled',
  };

  @override
  final Iterable<Type> types = const <Type>[RetryFailedResponseStateEnum];
  @override
  final String wireName = 'RetryFailedResponseStateEnum';

  @override
  Object serialize(Serializers serializers, RetryFailedResponseStateEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  RetryFailedResponseStateEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      RetryFailedResponseStateEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$RetryFailedResponse extends RetryFailedResponse {
  @override
  final String jobId;
  @override
  final int keptDoneCount;
  @override
  final BuiltList<String> retriedOutputIds;
  @override
  final RetryFailedResponseStateEnum state;

  factory _$RetryFailedResponse(
          [void Function(RetryFailedResponseBuilder)? updates]) =>
      (RetryFailedResponseBuilder()..update(updates))._build();

  _$RetryFailedResponse._(
      {required this.jobId,
      required this.keptDoneCount,
      required this.retriedOutputIds,
      required this.state})
      : super._();
  @override
  RetryFailedResponse rebuild(
          void Function(RetryFailedResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RetryFailedResponseBuilder toBuilder() =>
      RetryFailedResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RetryFailedResponse &&
        jobId == other.jobId &&
        keptDoneCount == other.keptDoneCount &&
        retriedOutputIds == other.retriedOutputIds &&
        state == other.state;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, jobId.hashCode);
    _$hash = $jc(_$hash, keptDoneCount.hashCode);
    _$hash = $jc(_$hash, retriedOutputIds.hashCode);
    _$hash = $jc(_$hash, state.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'RetryFailedResponse')
          ..add('jobId', jobId)
          ..add('keptDoneCount', keptDoneCount)
          ..add('retriedOutputIds', retriedOutputIds)
          ..add('state', state))
        .toString();
  }
}

class RetryFailedResponseBuilder
    implements Builder<RetryFailedResponse, RetryFailedResponseBuilder> {
  _$RetryFailedResponse? _$v;

  String? _jobId;
  String? get jobId => _$this._jobId;
  set jobId(String? jobId) => _$this._jobId = jobId;

  int? _keptDoneCount;
  int? get keptDoneCount => _$this._keptDoneCount;
  set keptDoneCount(int? keptDoneCount) =>
      _$this._keptDoneCount = keptDoneCount;

  ListBuilder<String>? _retriedOutputIds;
  ListBuilder<String> get retriedOutputIds =>
      _$this._retriedOutputIds ??= ListBuilder<String>();
  set retriedOutputIds(ListBuilder<String>? retriedOutputIds) =>
      _$this._retriedOutputIds = retriedOutputIds;

  RetryFailedResponseStateEnum? _state;
  RetryFailedResponseStateEnum? get state => _$this._state;
  set state(RetryFailedResponseStateEnum? state) => _$this._state = state;

  RetryFailedResponseBuilder() {
    RetryFailedResponse._defaults(this);
  }

  RetryFailedResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _jobId = $v.jobId;
      _keptDoneCount = $v.keptDoneCount;
      _retriedOutputIds = $v.retriedOutputIds.toBuilder();
      _state = $v.state;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RetryFailedResponse other) {
    _$v = other as _$RetryFailedResponse;
  }

  @override
  void update(void Function(RetryFailedResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RetryFailedResponse build() => _build();

  _$RetryFailedResponse _build() {
    _$RetryFailedResponse _$result;
    try {
      _$result = _$v ??
          _$RetryFailedResponse._(
            jobId: BuiltValueNullFieldError.checkNotNull(
                jobId, r'RetryFailedResponse', 'jobId'),
            keptDoneCount: BuiltValueNullFieldError.checkNotNull(
                keptDoneCount, r'RetryFailedResponse', 'keptDoneCount'),
            retriedOutputIds: retriedOutputIds.build(),
            state: BuiltValueNullFieldError.checkNotNull(
                state, r'RetryFailedResponse', 'state'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'retriedOutputIds';
        retriedOutputIds.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'RetryFailedResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
