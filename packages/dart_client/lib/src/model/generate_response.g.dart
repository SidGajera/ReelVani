// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'generate_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const GenerateResponseStateEnum _$generateResponseStateEnum_queued =
    const GenerateResponseStateEnum._('queued');
const GenerateResponseStateEnum _$generateResponseStateEnum_running =
    const GenerateResponseStateEnum._('running');
const GenerateResponseStateEnum _$generateResponseStateEnum_partial =
    const GenerateResponseStateEnum._('partial');
const GenerateResponseStateEnum _$generateResponseStateEnum_done =
    const GenerateResponseStateEnum._('done');
const GenerateResponseStateEnum _$generateResponseStateEnum_failed =
    const GenerateResponseStateEnum._('failed');
const GenerateResponseStateEnum _$generateResponseStateEnum_cancelled =
    const GenerateResponseStateEnum._('cancelled');

GenerateResponseStateEnum _$generateResponseStateEnumValueOf(String name) {
  switch (name) {
    case 'queued':
      return _$generateResponseStateEnum_queued;
    case 'running':
      return _$generateResponseStateEnum_running;
    case 'partial':
      return _$generateResponseStateEnum_partial;
    case 'done':
      return _$generateResponseStateEnum_done;
    case 'failed':
      return _$generateResponseStateEnum_failed;
    case 'cancelled':
      return _$generateResponseStateEnum_cancelled;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<GenerateResponseStateEnum> _$generateResponseStateEnumValues =
    BuiltSet<GenerateResponseStateEnum>(const <GenerateResponseStateEnum>[
  _$generateResponseStateEnum_queued,
  _$generateResponseStateEnum_running,
  _$generateResponseStateEnum_partial,
  _$generateResponseStateEnum_done,
  _$generateResponseStateEnum_failed,
  _$generateResponseStateEnum_cancelled,
]);

Serializer<GenerateResponseStateEnum> _$generateResponseStateEnumSerializer =
    _$GenerateResponseStateEnumSerializer();

class _$GenerateResponseStateEnumSerializer
    implements PrimitiveSerializer<GenerateResponseStateEnum> {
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
  final Iterable<Type> types = const <Type>[GenerateResponseStateEnum];
  @override
  final String wireName = 'GenerateResponseStateEnum';

  @override
  Object serialize(Serializers serializers, GenerateResponseStateEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  GenerateResponseStateEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      GenerateResponseStateEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$GenerateResponse extends GenerateResponse {
  @override
  final String businessId;
  @override
  final DateTime createdAt;
  @override
  final String jobId;
  @override
  final BuiltList<RenderOutputResponse> outputs;
  @override
  final String planCode;
  @override
  final int progressPct;
  @override
  final String projectId;
  @override
  final int? queuePosition;
  @override
  final String? reassurance;
  @override
  final String? stage;
  @override
  final GenerateResponseStateEnum state;
  @override
  final bool watermarkFree;

  factory _$GenerateResponse(
          [void Function(GenerateResponseBuilder)? updates]) =>
      (GenerateResponseBuilder()..update(updates))._build();

  _$GenerateResponse._(
      {required this.businessId,
      required this.createdAt,
      required this.jobId,
      required this.outputs,
      required this.planCode,
      required this.progressPct,
      required this.projectId,
      this.queuePosition,
      this.reassurance,
      this.stage,
      required this.state,
      required this.watermarkFree})
      : super._();
  @override
  GenerateResponse rebuild(void Function(GenerateResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  GenerateResponseBuilder toBuilder() =>
      GenerateResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is GenerateResponse &&
        businessId == other.businessId &&
        createdAt == other.createdAt &&
        jobId == other.jobId &&
        outputs == other.outputs &&
        planCode == other.planCode &&
        progressPct == other.progressPct &&
        projectId == other.projectId &&
        queuePosition == other.queuePosition &&
        reassurance == other.reassurance &&
        stage == other.stage &&
        state == other.state &&
        watermarkFree == other.watermarkFree;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, businessId.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, jobId.hashCode);
    _$hash = $jc(_$hash, outputs.hashCode);
    _$hash = $jc(_$hash, planCode.hashCode);
    _$hash = $jc(_$hash, progressPct.hashCode);
    _$hash = $jc(_$hash, projectId.hashCode);
    _$hash = $jc(_$hash, queuePosition.hashCode);
    _$hash = $jc(_$hash, reassurance.hashCode);
    _$hash = $jc(_$hash, stage.hashCode);
    _$hash = $jc(_$hash, state.hashCode);
    _$hash = $jc(_$hash, watermarkFree.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'GenerateResponse')
          ..add('businessId', businessId)
          ..add('createdAt', createdAt)
          ..add('jobId', jobId)
          ..add('outputs', outputs)
          ..add('planCode', planCode)
          ..add('progressPct', progressPct)
          ..add('projectId', projectId)
          ..add('queuePosition', queuePosition)
          ..add('reassurance', reassurance)
          ..add('stage', stage)
          ..add('state', state)
          ..add('watermarkFree', watermarkFree))
        .toString();
  }
}

class GenerateResponseBuilder
    implements Builder<GenerateResponse, GenerateResponseBuilder> {
  _$GenerateResponse? _$v;

  String? _businessId;
  String? get businessId => _$this._businessId;
  set businessId(String? businessId) => _$this._businessId = businessId;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  String? _jobId;
  String? get jobId => _$this._jobId;
  set jobId(String? jobId) => _$this._jobId = jobId;

  ListBuilder<RenderOutputResponse>? _outputs;
  ListBuilder<RenderOutputResponse> get outputs =>
      _$this._outputs ??= ListBuilder<RenderOutputResponse>();
  set outputs(ListBuilder<RenderOutputResponse>? outputs) =>
      _$this._outputs = outputs;

  String? _planCode;
  String? get planCode => _$this._planCode;
  set planCode(String? planCode) => _$this._planCode = planCode;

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

  String? _reassurance;
  String? get reassurance => _$this._reassurance;
  set reassurance(String? reassurance) => _$this._reassurance = reassurance;

  String? _stage;
  String? get stage => _$this._stage;
  set stage(String? stage) => _$this._stage = stage;

  GenerateResponseStateEnum? _state;
  GenerateResponseStateEnum? get state => _$this._state;
  set state(GenerateResponseStateEnum? state) => _$this._state = state;

  bool? _watermarkFree;
  bool? get watermarkFree => _$this._watermarkFree;
  set watermarkFree(bool? watermarkFree) =>
      _$this._watermarkFree = watermarkFree;

  GenerateResponseBuilder() {
    GenerateResponse._defaults(this);
  }

  GenerateResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _businessId = $v.businessId;
      _createdAt = $v.createdAt;
      _jobId = $v.jobId;
      _outputs = $v.outputs.toBuilder();
      _planCode = $v.planCode;
      _progressPct = $v.progressPct;
      _projectId = $v.projectId;
      _queuePosition = $v.queuePosition;
      _reassurance = $v.reassurance;
      _stage = $v.stage;
      _state = $v.state;
      _watermarkFree = $v.watermarkFree;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(GenerateResponse other) {
    _$v = other as _$GenerateResponse;
  }

  @override
  void update(void Function(GenerateResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  GenerateResponse build() => _build();

  _$GenerateResponse _build() {
    _$GenerateResponse _$result;
    try {
      _$result = _$v ??
          _$GenerateResponse._(
            businessId: BuiltValueNullFieldError.checkNotNull(
                businessId, r'GenerateResponse', 'businessId'),
            createdAt: BuiltValueNullFieldError.checkNotNull(
                createdAt, r'GenerateResponse', 'createdAt'),
            jobId: BuiltValueNullFieldError.checkNotNull(
                jobId, r'GenerateResponse', 'jobId'),
            outputs: outputs.build(),
            planCode: BuiltValueNullFieldError.checkNotNull(
                planCode, r'GenerateResponse', 'planCode'),
            progressPct: BuiltValueNullFieldError.checkNotNull(
                progressPct, r'GenerateResponse', 'progressPct'),
            projectId: BuiltValueNullFieldError.checkNotNull(
                projectId, r'GenerateResponse', 'projectId'),
            queuePosition: queuePosition,
            reassurance: reassurance,
            stage: stage,
            state: BuiltValueNullFieldError.checkNotNull(
                state, r'GenerateResponse', 'state'),
            watermarkFree: BuiltValueNullFieldError.checkNotNull(
                watermarkFree, r'GenerateResponse', 'watermarkFree'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'outputs';
        outputs.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'GenerateResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
