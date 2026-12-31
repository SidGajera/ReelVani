// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'job_output_item.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const JobOutputItemStateEnum _$jobOutputItemStateEnum_queued =
    const JobOutputItemStateEnum._('queued');
const JobOutputItemStateEnum _$jobOutputItemStateEnum_running =
    const JobOutputItemStateEnum._('running');
const JobOutputItemStateEnum _$jobOutputItemStateEnum_partial =
    const JobOutputItemStateEnum._('partial');
const JobOutputItemStateEnum _$jobOutputItemStateEnum_done =
    const JobOutputItemStateEnum._('done');
const JobOutputItemStateEnum _$jobOutputItemStateEnum_failed =
    const JobOutputItemStateEnum._('failed');
const JobOutputItemStateEnum _$jobOutputItemStateEnum_cancelled =
    const JobOutputItemStateEnum._('cancelled');

JobOutputItemStateEnum _$jobOutputItemStateEnumValueOf(String name) {
  switch (name) {
    case 'queued':
      return _$jobOutputItemStateEnum_queued;
    case 'running':
      return _$jobOutputItemStateEnum_running;
    case 'partial':
      return _$jobOutputItemStateEnum_partial;
    case 'done':
      return _$jobOutputItemStateEnum_done;
    case 'failed':
      return _$jobOutputItemStateEnum_failed;
    case 'cancelled':
      return _$jobOutputItemStateEnum_cancelled;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<JobOutputItemStateEnum> _$jobOutputItemStateEnumValues =
    BuiltSet<JobOutputItemStateEnum>(const <JobOutputItemStateEnum>[
  _$jobOutputItemStateEnum_queued,
  _$jobOutputItemStateEnum_running,
  _$jobOutputItemStateEnum_partial,
  _$jobOutputItemStateEnum_done,
  _$jobOutputItemStateEnum_failed,
  _$jobOutputItemStateEnum_cancelled,
]);

Serializer<JobOutputItemStateEnum> _$jobOutputItemStateEnumSerializer =
    _$JobOutputItemStateEnumSerializer();

class _$JobOutputItemStateEnumSerializer
    implements PrimitiveSerializer<JobOutputItemStateEnum> {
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
  final Iterable<Type> types = const <Type>[JobOutputItemStateEnum];
  @override
  final String wireName = 'JobOutputItemStateEnum';

  @override
  Object serialize(Serializers serializers, JobOutputItemStateEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  JobOutputItemStateEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      JobOutputItemStateEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$JobOutputItem extends JobOutputItem {
  @override
  final String? assetId;
  @override
  final String? errorCode;
  @override
  final String id;
  @override
  final String kind;
  @override
  final int? progressPct;
  @override
  final JobOutputItemStateEnum state;
  @override
  final String? variant;

  factory _$JobOutputItem([void Function(JobOutputItemBuilder)? updates]) =>
      (JobOutputItemBuilder()..update(updates))._build();

  _$JobOutputItem._(
      {this.assetId,
      this.errorCode,
      required this.id,
      required this.kind,
      this.progressPct,
      required this.state,
      this.variant})
      : super._();
  @override
  JobOutputItem rebuild(void Function(JobOutputItemBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  JobOutputItemBuilder toBuilder() => JobOutputItemBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is JobOutputItem &&
        assetId == other.assetId &&
        errorCode == other.errorCode &&
        id == other.id &&
        kind == other.kind &&
        progressPct == other.progressPct &&
        state == other.state &&
        variant == other.variant;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, assetId.hashCode);
    _$hash = $jc(_$hash, errorCode.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, kind.hashCode);
    _$hash = $jc(_$hash, progressPct.hashCode);
    _$hash = $jc(_$hash, state.hashCode);
    _$hash = $jc(_$hash, variant.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'JobOutputItem')
          ..add('assetId', assetId)
          ..add('errorCode', errorCode)
          ..add('id', id)
          ..add('kind', kind)
          ..add('progressPct', progressPct)
          ..add('state', state)
          ..add('variant', variant))
        .toString();
  }
}

class JobOutputItemBuilder
    implements Builder<JobOutputItem, JobOutputItemBuilder> {
  _$JobOutputItem? _$v;

  String? _assetId;
  String? get assetId => _$this._assetId;
  set assetId(String? assetId) => _$this._assetId = assetId;

  String? _errorCode;
  String? get errorCode => _$this._errorCode;
  set errorCode(String? errorCode) => _$this._errorCode = errorCode;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _kind;
  String? get kind => _$this._kind;
  set kind(String? kind) => _$this._kind = kind;

  int? _progressPct;
  int? get progressPct => _$this._progressPct;
  set progressPct(int? progressPct) => _$this._progressPct = progressPct;

  JobOutputItemStateEnum? _state;
  JobOutputItemStateEnum? get state => _$this._state;
  set state(JobOutputItemStateEnum? state) => _$this._state = state;

  String? _variant;
  String? get variant => _$this._variant;
  set variant(String? variant) => _$this._variant = variant;

  JobOutputItemBuilder() {
    JobOutputItem._defaults(this);
  }

  JobOutputItemBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _assetId = $v.assetId;
      _errorCode = $v.errorCode;
      _id = $v.id;
      _kind = $v.kind;
      _progressPct = $v.progressPct;
      _state = $v.state;
      _variant = $v.variant;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(JobOutputItem other) {
    _$v = other as _$JobOutputItem;
  }

  @override
  void update(void Function(JobOutputItemBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  JobOutputItem build() => _build();

  _$JobOutputItem _build() {
    final _$result = _$v ??
        _$JobOutputItem._(
          assetId: assetId,
          errorCode: errorCode,
          id: BuiltValueNullFieldError.checkNotNull(id, r'JobOutputItem', 'id'),
          kind: BuiltValueNullFieldError.checkNotNull(
              kind, r'JobOutputItem', 'kind'),
          progressPct: progressPct,
          state: BuiltValueNullFieldError.checkNotNull(
              state, r'JobOutputItem', 'state'),
          variant: variant,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
