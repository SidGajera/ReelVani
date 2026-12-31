// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'job_cancel_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const JobCancelResponseStateEnum _$jobCancelResponseStateEnum_queued =
    const JobCancelResponseStateEnum._('queued');
const JobCancelResponseStateEnum _$jobCancelResponseStateEnum_running =
    const JobCancelResponseStateEnum._('running');
const JobCancelResponseStateEnum _$jobCancelResponseStateEnum_partial =
    const JobCancelResponseStateEnum._('partial');
const JobCancelResponseStateEnum _$jobCancelResponseStateEnum_done =
    const JobCancelResponseStateEnum._('done');
const JobCancelResponseStateEnum _$jobCancelResponseStateEnum_failed =
    const JobCancelResponseStateEnum._('failed');
const JobCancelResponseStateEnum _$jobCancelResponseStateEnum_cancelled =
    const JobCancelResponseStateEnum._('cancelled');

JobCancelResponseStateEnum _$jobCancelResponseStateEnumValueOf(String name) {
  switch (name) {
    case 'queued':
      return _$jobCancelResponseStateEnum_queued;
    case 'running':
      return _$jobCancelResponseStateEnum_running;
    case 'partial':
      return _$jobCancelResponseStateEnum_partial;
    case 'done':
      return _$jobCancelResponseStateEnum_done;
    case 'failed':
      return _$jobCancelResponseStateEnum_failed;
    case 'cancelled':
      return _$jobCancelResponseStateEnum_cancelled;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<JobCancelResponseStateEnum> _$jobCancelResponseStateEnumValues =
    BuiltSet<JobCancelResponseStateEnum>(const <JobCancelResponseStateEnum>[
  _$jobCancelResponseStateEnum_queued,
  _$jobCancelResponseStateEnum_running,
  _$jobCancelResponseStateEnum_partial,
  _$jobCancelResponseStateEnum_done,
  _$jobCancelResponseStateEnum_failed,
  _$jobCancelResponseStateEnum_cancelled,
]);

Serializer<JobCancelResponseStateEnum> _$jobCancelResponseStateEnumSerializer =
    _$JobCancelResponseStateEnumSerializer();

class _$JobCancelResponseStateEnumSerializer
    implements PrimitiveSerializer<JobCancelResponseStateEnum> {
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
  final Iterable<Type> types = const <Type>[JobCancelResponseStateEnum];
  @override
  final String wireName = 'JobCancelResponseStateEnum';

  @override
  Object serialize(Serializers serializers, JobCancelResponseStateEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  JobCancelResponseStateEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      JobCancelResponseStateEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$JobCancelResponse extends JobCancelResponse {
  @override
  final bool? cancelRequested;
  @override
  final String id;
  @override
  final bool? keptExistingOutputs;
  @override
  final JobCancelResponseStateEnum state;

  factory _$JobCancelResponse(
          [void Function(JobCancelResponseBuilder)? updates]) =>
      (JobCancelResponseBuilder()..update(updates))._build();

  _$JobCancelResponse._(
      {this.cancelRequested,
      required this.id,
      this.keptExistingOutputs,
      required this.state})
      : super._();
  @override
  JobCancelResponse rebuild(void Function(JobCancelResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  JobCancelResponseBuilder toBuilder() =>
      JobCancelResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is JobCancelResponse &&
        cancelRequested == other.cancelRequested &&
        id == other.id &&
        keptExistingOutputs == other.keptExistingOutputs &&
        state == other.state;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, cancelRequested.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, keptExistingOutputs.hashCode);
    _$hash = $jc(_$hash, state.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'JobCancelResponse')
          ..add('cancelRequested', cancelRequested)
          ..add('id', id)
          ..add('keptExistingOutputs', keptExistingOutputs)
          ..add('state', state))
        .toString();
  }
}

class JobCancelResponseBuilder
    implements Builder<JobCancelResponse, JobCancelResponseBuilder> {
  _$JobCancelResponse? _$v;

  bool? _cancelRequested;
  bool? get cancelRequested => _$this._cancelRequested;
  set cancelRequested(bool? cancelRequested) =>
      _$this._cancelRequested = cancelRequested;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  bool? _keptExistingOutputs;
  bool? get keptExistingOutputs => _$this._keptExistingOutputs;
  set keptExistingOutputs(bool? keptExistingOutputs) =>
      _$this._keptExistingOutputs = keptExistingOutputs;

  JobCancelResponseStateEnum? _state;
  JobCancelResponseStateEnum? get state => _$this._state;
  set state(JobCancelResponseStateEnum? state) => _$this._state = state;

  JobCancelResponseBuilder() {
    JobCancelResponse._defaults(this);
  }

  JobCancelResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _cancelRequested = $v.cancelRequested;
      _id = $v.id;
      _keptExistingOutputs = $v.keptExistingOutputs;
      _state = $v.state;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(JobCancelResponse other) {
    _$v = other as _$JobCancelResponse;
  }

  @override
  void update(void Function(JobCancelResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  JobCancelResponse build() => _build();

  _$JobCancelResponse _build() {
    final _$result = _$v ??
        _$JobCancelResponse._(
          cancelRequested: cancelRequested,
          id: BuiltValueNullFieldError.checkNotNull(
              id, r'JobCancelResponse', 'id'),
          keptExistingOutputs: keptExistingOutputs,
          state: BuiltValueNullFieldError.checkNotNull(
              state, r'JobCancelResponse', 'state'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
