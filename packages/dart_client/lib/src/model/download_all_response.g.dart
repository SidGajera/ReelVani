// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'download_all_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const DownloadAllResponseStatusEnum _$downloadAllResponseStatusEnum_queued =
    const DownloadAllResponseStatusEnum._('queued');

DownloadAllResponseStatusEnum _$downloadAllResponseStatusEnumValueOf(
    String name) {
  switch (name) {
    case 'queued':
      return _$downloadAllResponseStatusEnum_queued;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<DownloadAllResponseStatusEnum>
    _$downloadAllResponseStatusEnumValues = BuiltSet<
        DownloadAllResponseStatusEnum>(const <DownloadAllResponseStatusEnum>[
  _$downloadAllResponseStatusEnum_queued,
]);

Serializer<DownloadAllResponseStatusEnum>
    _$downloadAllResponseStatusEnumSerializer =
    _$DownloadAllResponseStatusEnumSerializer();

class _$DownloadAllResponseStatusEnumSerializer
    implements PrimitiveSerializer<DownloadAllResponseStatusEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'queued': 'queued',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'queued': 'queued',
  };

  @override
  final Iterable<Type> types = const <Type>[DownloadAllResponseStatusEnum];
  @override
  final String wireName = 'DownloadAllResponseStatusEnum';

  @override
  Object serialize(
          Serializers serializers, DownloadAllResponseStatusEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  DownloadAllResponseStatusEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      DownloadAllResponseStatusEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$DownloadAllResponse extends DownloadAllResponse {
  @override
  final String jobId;
  @override
  final String? message;
  @override
  final int outputCount;
  @override
  final DownloadAllResponseStatusEnum? status;

  factory _$DownloadAllResponse(
          [void Function(DownloadAllResponseBuilder)? updates]) =>
      (DownloadAllResponseBuilder()..update(updates))._build();

  _$DownloadAllResponse._(
      {required this.jobId,
      this.message,
      required this.outputCount,
      this.status})
      : super._();
  @override
  DownloadAllResponse rebuild(
          void Function(DownloadAllResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  DownloadAllResponseBuilder toBuilder() =>
      DownloadAllResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is DownloadAllResponse &&
        jobId == other.jobId &&
        message == other.message &&
        outputCount == other.outputCount &&
        status == other.status;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, jobId.hashCode);
    _$hash = $jc(_$hash, message.hashCode);
    _$hash = $jc(_$hash, outputCount.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'DownloadAllResponse')
          ..add('jobId', jobId)
          ..add('message', message)
          ..add('outputCount', outputCount)
          ..add('status', status))
        .toString();
  }
}

class DownloadAllResponseBuilder
    implements Builder<DownloadAllResponse, DownloadAllResponseBuilder> {
  _$DownloadAllResponse? _$v;

  String? _jobId;
  String? get jobId => _$this._jobId;
  set jobId(String? jobId) => _$this._jobId = jobId;

  String? _message;
  String? get message => _$this._message;
  set message(String? message) => _$this._message = message;

  int? _outputCount;
  int? get outputCount => _$this._outputCount;
  set outputCount(int? outputCount) => _$this._outputCount = outputCount;

  DownloadAllResponseStatusEnum? _status;
  DownloadAllResponseStatusEnum? get status => _$this._status;
  set status(DownloadAllResponseStatusEnum? status) => _$this._status = status;

  DownloadAllResponseBuilder() {
    DownloadAllResponse._defaults(this);
  }

  DownloadAllResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _jobId = $v.jobId;
      _message = $v.message;
      _outputCount = $v.outputCount;
      _status = $v.status;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(DownloadAllResponse other) {
    _$v = other as _$DownloadAllResponse;
  }

  @override
  void update(void Function(DownloadAllResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  DownloadAllResponse build() => _build();

  _$DownloadAllResponse _build() {
    final _$result = _$v ??
        _$DownloadAllResponse._(
          jobId: BuiltValueNullFieldError.checkNotNull(
              jobId, r'DownloadAllResponse', 'jobId'),
          message: message,
          outputCount: BuiltValueNullFieldError.checkNotNull(
              outputCount, r'DownloadAllResponse', 'outputCount'),
          status: status,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
