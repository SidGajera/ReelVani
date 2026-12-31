// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'job_create_body.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const JobCreateBodyQueueEnum _$jobCreateBodyQueueEnum_media =
    const JobCreateBodyQueueEnum._('media');
const JobCreateBodyQueueEnum _$jobCreateBodyQueueEnum_asr =
    const JobCreateBodyQueueEnum._('asr');
const JobCreateBodyQueueEnum _$jobCreateBodyQueueEnum_render =
    const JobCreateBodyQueueEnum._('render');

JobCreateBodyQueueEnum _$jobCreateBodyQueueEnumValueOf(String name) {
  switch (name) {
    case 'media':
      return _$jobCreateBodyQueueEnum_media;
    case 'asr':
      return _$jobCreateBodyQueueEnum_asr;
    case 'render':
      return _$jobCreateBodyQueueEnum_render;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<JobCreateBodyQueueEnum> _$jobCreateBodyQueueEnumValues =
    BuiltSet<JobCreateBodyQueueEnum>(const <JobCreateBodyQueueEnum>[
  _$jobCreateBodyQueueEnum_media,
  _$jobCreateBodyQueueEnum_asr,
  _$jobCreateBodyQueueEnum_render,
]);

Serializer<JobCreateBodyQueueEnum> _$jobCreateBodyQueueEnumSerializer =
    _$JobCreateBodyQueueEnumSerializer();

class _$JobCreateBodyQueueEnumSerializer
    implements PrimitiveSerializer<JobCreateBodyQueueEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'media': 'media',
    'asr': 'asr',
    'render': 'render',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'media': 'media',
    'asr': 'asr',
    'render': 'render',
  };

  @override
  final Iterable<Type> types = const <Type>[JobCreateBodyQueueEnum];
  @override
  final String wireName = 'JobCreateBodyQueueEnum';

  @override
  Object serialize(Serializers serializers, JobCreateBodyQueueEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  JobCreateBodyQueueEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      JobCreateBodyQueueEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$JobCreateBody extends JobCreateBody {
  @override
  final String idempotencyKey;
  @override
  final BuiltMap<String, JsonObject?>? optionsJson;
  @override
  final String projectId;
  @override
  final JobCreateBodyQueueEnum? queue;

  factory _$JobCreateBody([void Function(JobCreateBodyBuilder)? updates]) =>
      (JobCreateBodyBuilder()..update(updates))._build();

  _$JobCreateBody._(
      {required this.idempotencyKey,
      this.optionsJson,
      required this.projectId,
      this.queue})
      : super._();
  @override
  JobCreateBody rebuild(void Function(JobCreateBodyBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  JobCreateBodyBuilder toBuilder() => JobCreateBodyBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is JobCreateBody &&
        idempotencyKey == other.idempotencyKey &&
        optionsJson == other.optionsJson &&
        projectId == other.projectId &&
        queue == other.queue;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, idempotencyKey.hashCode);
    _$hash = $jc(_$hash, optionsJson.hashCode);
    _$hash = $jc(_$hash, projectId.hashCode);
    _$hash = $jc(_$hash, queue.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'JobCreateBody')
          ..add('idempotencyKey', idempotencyKey)
          ..add('optionsJson', optionsJson)
          ..add('projectId', projectId)
          ..add('queue', queue))
        .toString();
  }
}

class JobCreateBodyBuilder
    implements Builder<JobCreateBody, JobCreateBodyBuilder> {
  _$JobCreateBody? _$v;

  String? _idempotencyKey;
  String? get idempotencyKey => _$this._idempotencyKey;
  set idempotencyKey(String? idempotencyKey) =>
      _$this._idempotencyKey = idempotencyKey;

  MapBuilder<String, JsonObject?>? _optionsJson;
  MapBuilder<String, JsonObject?> get optionsJson =>
      _$this._optionsJson ??= MapBuilder<String, JsonObject?>();
  set optionsJson(MapBuilder<String, JsonObject?>? optionsJson) =>
      _$this._optionsJson = optionsJson;

  String? _projectId;
  String? get projectId => _$this._projectId;
  set projectId(String? projectId) => _$this._projectId = projectId;

  JobCreateBodyQueueEnum? _queue;
  JobCreateBodyQueueEnum? get queue => _$this._queue;
  set queue(JobCreateBodyQueueEnum? queue) => _$this._queue = queue;

  JobCreateBodyBuilder() {
    JobCreateBody._defaults(this);
  }

  JobCreateBodyBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _idempotencyKey = $v.idempotencyKey;
      _optionsJson = $v.optionsJson?.toBuilder();
      _projectId = $v.projectId;
      _queue = $v.queue;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(JobCreateBody other) {
    _$v = other as _$JobCreateBody;
  }

  @override
  void update(void Function(JobCreateBodyBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  JobCreateBody build() => _build();

  _$JobCreateBody _build() {
    _$JobCreateBody _$result;
    try {
      _$result = _$v ??
          _$JobCreateBody._(
            idempotencyKey: BuiltValueNullFieldError.checkNotNull(
                idempotencyKey, r'JobCreateBody', 'idempotencyKey'),
            optionsJson: _optionsJson?.build(),
            projectId: BuiltValueNullFieldError.checkNotNull(
                projectId, r'JobCreateBody', 'projectId'),
            queue: queue,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'optionsJson';
        _optionsJson?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'JobCreateBody', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
