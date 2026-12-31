// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'job_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const JobResponseStateEnum _$jobResponseStateEnum_queued =
    const JobResponseStateEnum._('queued');
const JobResponseStateEnum _$jobResponseStateEnum_running =
    const JobResponseStateEnum._('running');
const JobResponseStateEnum _$jobResponseStateEnum_partial =
    const JobResponseStateEnum._('partial');
const JobResponseStateEnum _$jobResponseStateEnum_done =
    const JobResponseStateEnum._('done');
const JobResponseStateEnum _$jobResponseStateEnum_failed =
    const JobResponseStateEnum._('failed');
const JobResponseStateEnum _$jobResponseStateEnum_cancelled =
    const JobResponseStateEnum._('cancelled');

JobResponseStateEnum _$jobResponseStateEnumValueOf(String name) {
  switch (name) {
    case 'queued':
      return _$jobResponseStateEnum_queued;
    case 'running':
      return _$jobResponseStateEnum_running;
    case 'partial':
      return _$jobResponseStateEnum_partial;
    case 'done':
      return _$jobResponseStateEnum_done;
    case 'failed':
      return _$jobResponseStateEnum_failed;
    case 'cancelled':
      return _$jobResponseStateEnum_cancelled;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<JobResponseStateEnum> _$jobResponseStateEnumValues =
    BuiltSet<JobResponseStateEnum>(const <JobResponseStateEnum>[
  _$jobResponseStateEnum_queued,
  _$jobResponseStateEnum_running,
  _$jobResponseStateEnum_partial,
  _$jobResponseStateEnum_done,
  _$jobResponseStateEnum_failed,
  _$jobResponseStateEnum_cancelled,
]);

Serializer<JobResponseStateEnum> _$jobResponseStateEnumSerializer =
    _$JobResponseStateEnumSerializer();

class _$JobResponseStateEnumSerializer
    implements PrimitiveSerializer<JobResponseStateEnum> {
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
  final Iterable<Type> types = const <Type>[JobResponseStateEnum];
  @override
  final String wireName = 'JobResponseStateEnum';

  @override
  Object serialize(Serializers serializers, JobResponseStateEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  JobResponseStateEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      JobResponseStateEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$JobResponse extends JobResponse {
  @override
  final int attempt;
  @override
  final String businessId;
  @override
  final DateTime? createdAt;
  @override
  final String? errorCode;
  @override
  final DateTime? finishedAt;
  @override
  final String? friendlyMessage;
  @override
  final String id;
  @override
  final BuiltList<JobOutputItem>? outputs;
  @override
  final int progressPct;
  @override
  final String projectId;
  @override
  final int? queuePosition;
  @override
  final String? stage;
  @override
  final DateTime? startedAt;
  @override
  final JobResponseStateEnum state;

  factory _$JobResponse([void Function(JobResponseBuilder)? updates]) =>
      (JobResponseBuilder()..update(updates))._build();

  _$JobResponse._(
      {required this.attempt,
      required this.businessId,
      this.createdAt,
      this.errorCode,
      this.finishedAt,
      this.friendlyMessage,
      required this.id,
      this.outputs,
      required this.progressPct,
      required this.projectId,
      this.queuePosition,
      this.stage,
      this.startedAt,
      required this.state})
      : super._();
  @override
  JobResponse rebuild(void Function(JobResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  JobResponseBuilder toBuilder() => JobResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is JobResponse &&
        attempt == other.attempt &&
        businessId == other.businessId &&
        createdAt == other.createdAt &&
        errorCode == other.errorCode &&
        finishedAt == other.finishedAt &&
        friendlyMessage == other.friendlyMessage &&
        id == other.id &&
        outputs == other.outputs &&
        progressPct == other.progressPct &&
        projectId == other.projectId &&
        queuePosition == other.queuePosition &&
        stage == other.stage &&
        startedAt == other.startedAt &&
        state == other.state;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, attempt.hashCode);
    _$hash = $jc(_$hash, businessId.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, errorCode.hashCode);
    _$hash = $jc(_$hash, finishedAt.hashCode);
    _$hash = $jc(_$hash, friendlyMessage.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, outputs.hashCode);
    _$hash = $jc(_$hash, progressPct.hashCode);
    _$hash = $jc(_$hash, projectId.hashCode);
    _$hash = $jc(_$hash, queuePosition.hashCode);
    _$hash = $jc(_$hash, stage.hashCode);
    _$hash = $jc(_$hash, startedAt.hashCode);
    _$hash = $jc(_$hash, state.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'JobResponse')
          ..add('attempt', attempt)
          ..add('businessId', businessId)
          ..add('createdAt', createdAt)
          ..add('errorCode', errorCode)
          ..add('finishedAt', finishedAt)
          ..add('friendlyMessage', friendlyMessage)
          ..add('id', id)
          ..add('outputs', outputs)
          ..add('progressPct', progressPct)
          ..add('projectId', projectId)
          ..add('queuePosition', queuePosition)
          ..add('stage', stage)
          ..add('startedAt', startedAt)
          ..add('state', state))
        .toString();
  }
}

class JobResponseBuilder implements Builder<JobResponse, JobResponseBuilder> {
  _$JobResponse? _$v;

  int? _attempt;
  int? get attempt => _$this._attempt;
  set attempt(int? attempt) => _$this._attempt = attempt;

  String? _businessId;
  String? get businessId => _$this._businessId;
  set businessId(String? businessId) => _$this._businessId = businessId;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  String? _errorCode;
  String? get errorCode => _$this._errorCode;
  set errorCode(String? errorCode) => _$this._errorCode = errorCode;

  DateTime? _finishedAt;
  DateTime? get finishedAt => _$this._finishedAt;
  set finishedAt(DateTime? finishedAt) => _$this._finishedAt = finishedAt;

  String? _friendlyMessage;
  String? get friendlyMessage => _$this._friendlyMessage;
  set friendlyMessage(String? friendlyMessage) =>
      _$this._friendlyMessage = friendlyMessage;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  ListBuilder<JobOutputItem>? _outputs;
  ListBuilder<JobOutputItem> get outputs =>
      _$this._outputs ??= ListBuilder<JobOutputItem>();
  set outputs(ListBuilder<JobOutputItem>? outputs) => _$this._outputs = outputs;

  int? _progressPct;
  int? get progressPct => _$this._progressPct;
  set progressPct(int? progressPct) => _$this._progressPct = progressPct;

  String? _projectId;
  String? get projectId => _$this._projectId;
  set projectId(String? projectId) => _$this._projectId = projectId;

  int? _queuePosition;
  int? get queuePosition => _$this._queuePosition;
  set queuePosition(int? queuePosition) =>
      _$this._queuePosition = queuePosition;

  String? _stage;
  String? get stage => _$this._stage;
  set stage(String? stage) => _$this._stage = stage;

  DateTime? _startedAt;
  DateTime? get startedAt => _$this._startedAt;
  set startedAt(DateTime? startedAt) => _$this._startedAt = startedAt;

  JobResponseStateEnum? _state;
  JobResponseStateEnum? get state => _$this._state;
  set state(JobResponseStateEnum? state) => _$this._state = state;

  JobResponseBuilder() {
    JobResponse._defaults(this);
  }

  JobResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _attempt = $v.attempt;
      _businessId = $v.businessId;
      _createdAt = $v.createdAt;
      _errorCode = $v.errorCode;
      _finishedAt = $v.finishedAt;
      _friendlyMessage = $v.friendlyMessage;
      _id = $v.id;
      _outputs = $v.outputs?.toBuilder();
      _progressPct = $v.progressPct;
      _projectId = $v.projectId;
      _queuePosition = $v.queuePosition;
      _stage = $v.stage;
      _startedAt = $v.startedAt;
      _state = $v.state;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(JobResponse other) {
    _$v = other as _$JobResponse;
  }

  @override
  void update(void Function(JobResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  JobResponse build() => _build();

  _$JobResponse _build() {
    _$JobResponse _$result;
    try {
      _$result = _$v ??
          _$JobResponse._(
            attempt: BuiltValueNullFieldError.checkNotNull(
                attempt, r'JobResponse', 'attempt'),
            businessId: BuiltValueNullFieldError.checkNotNull(
                businessId, r'JobResponse', 'businessId'),
            createdAt: createdAt,
            errorCode: errorCode,
            finishedAt: finishedAt,
            friendlyMessage: friendlyMessage,
            id: BuiltValueNullFieldError.checkNotNull(id, r'JobResponse', 'id'),
            outputs: _outputs?.build(),
            progressPct: BuiltValueNullFieldError.checkNotNull(
                progressPct, r'JobResponse', 'progressPct'),
            projectId: BuiltValueNullFieldError.checkNotNull(
                projectId, r'JobResponse', 'projectId'),
            queuePosition: queuePosition,
            stage: stage,
            startedAt: startedAt,
            state: BuiltValueNullFieldError.checkNotNull(
                state, r'JobResponse', 'state'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'outputs';
        _outputs?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'JobResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
