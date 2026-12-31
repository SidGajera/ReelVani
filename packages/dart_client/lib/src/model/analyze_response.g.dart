// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'analyze_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AnalyzeResponseStatusEnum _$analyzeResponseStatusEnum_queued =
    const AnalyzeResponseStatusEnum._('queued');

AnalyzeResponseStatusEnum _$analyzeResponseStatusEnumValueOf(String name) {
  switch (name) {
    case 'queued':
      return _$analyzeResponseStatusEnum_queued;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AnalyzeResponseStatusEnum> _$analyzeResponseStatusEnumValues =
    BuiltSet<AnalyzeResponseStatusEnum>(const <AnalyzeResponseStatusEnum>[
  _$analyzeResponseStatusEnum_queued,
]);

Serializer<AnalyzeResponseStatusEnum> _$analyzeResponseStatusEnumSerializer =
    _$AnalyzeResponseStatusEnumSerializer();

class _$AnalyzeResponseStatusEnumSerializer
    implements PrimitiveSerializer<AnalyzeResponseStatusEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'queued': 'queued',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'queued': 'queued',
  };

  @override
  final Iterable<Type> types = const <Type>[AnalyzeResponseStatusEnum];
  @override
  final String wireName = 'AnalyzeResponseStatusEnum';

  @override
  Object serialize(Serializers serializers, AnalyzeResponseStatusEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AnalyzeResponseStatusEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AnalyzeResponseStatusEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AnalyzeResponse extends AnalyzeResponse {
  @override
  final String jobId;
  @override
  final String projectId;
  @override
  final AnalyzeResponseStatusEnum? status;

  factory _$AnalyzeResponse([void Function(AnalyzeResponseBuilder)? updates]) =>
      (AnalyzeResponseBuilder()..update(updates))._build();

  _$AnalyzeResponse._(
      {required this.jobId, required this.projectId, this.status})
      : super._();
  @override
  AnalyzeResponse rebuild(void Function(AnalyzeResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AnalyzeResponseBuilder toBuilder() => AnalyzeResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AnalyzeResponse &&
        jobId == other.jobId &&
        projectId == other.projectId &&
        status == other.status;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, jobId.hashCode);
    _$hash = $jc(_$hash, projectId.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AnalyzeResponse')
          ..add('jobId', jobId)
          ..add('projectId', projectId)
          ..add('status', status))
        .toString();
  }
}

class AnalyzeResponseBuilder
    implements Builder<AnalyzeResponse, AnalyzeResponseBuilder> {
  _$AnalyzeResponse? _$v;

  String? _jobId;
  String? get jobId => _$this._jobId;
  set jobId(String? jobId) => _$this._jobId = jobId;

  String? _projectId;
  String? get projectId => _$this._projectId;
  set projectId(String? projectId) => _$this._projectId = projectId;

  AnalyzeResponseStatusEnum? _status;
  AnalyzeResponseStatusEnum? get status => _$this._status;
  set status(AnalyzeResponseStatusEnum? status) => _$this._status = status;

  AnalyzeResponseBuilder() {
    AnalyzeResponse._defaults(this);
  }

  AnalyzeResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _jobId = $v.jobId;
      _projectId = $v.projectId;
      _status = $v.status;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AnalyzeResponse other) {
    _$v = other as _$AnalyzeResponse;
  }

  @override
  void update(void Function(AnalyzeResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AnalyzeResponse build() => _build();

  _$AnalyzeResponse _build() {
    final _$result = _$v ??
        _$AnalyzeResponse._(
          jobId: BuiltValueNullFieldError.checkNotNull(
              jobId, r'AnalyzeResponse', 'jobId'),
          projectId: BuiltValueNullFieldError.checkNotNull(
              projectId, r'AnalyzeResponse', 'projectId'),
          status: status,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
