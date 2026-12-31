// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'upload_complete_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const UploadCompleteResponseStatusEnum
    _$uploadCompleteResponseStatusEnum_uploading =
    const UploadCompleteResponseStatusEnum._('uploading');
const UploadCompleteResponseStatusEnum
    _$uploadCompleteResponseStatusEnum_ready =
    const UploadCompleteResponseStatusEnum._('ready');
const UploadCompleteResponseStatusEnum
    _$uploadCompleteResponseStatusEnum_rejected =
    const UploadCompleteResponseStatusEnum._('rejected');

UploadCompleteResponseStatusEnum _$uploadCompleteResponseStatusEnumValueOf(
    String name) {
  switch (name) {
    case 'uploading':
      return _$uploadCompleteResponseStatusEnum_uploading;
    case 'ready':
      return _$uploadCompleteResponseStatusEnum_ready;
    case 'rejected':
      return _$uploadCompleteResponseStatusEnum_rejected;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<UploadCompleteResponseStatusEnum>
    _$uploadCompleteResponseStatusEnumValues = BuiltSet<
        UploadCompleteResponseStatusEnum>(const <UploadCompleteResponseStatusEnum>[
  _$uploadCompleteResponseStatusEnum_uploading,
  _$uploadCompleteResponseStatusEnum_ready,
  _$uploadCompleteResponseStatusEnum_rejected,
]);

Serializer<UploadCompleteResponseStatusEnum>
    _$uploadCompleteResponseStatusEnumSerializer =
    _$UploadCompleteResponseStatusEnumSerializer();

class _$UploadCompleteResponseStatusEnumSerializer
    implements PrimitiveSerializer<UploadCompleteResponseStatusEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'uploading': 'uploading',
    'ready': 'ready',
    'rejected': 'rejected',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'uploading': 'uploading',
    'ready': 'ready',
    'rejected': 'rejected',
  };

  @override
  final Iterable<Type> types = const <Type>[UploadCompleteResponseStatusEnum];
  @override
  final String wireName = 'UploadCompleteResponseStatusEnum';

  @override
  Object serialize(
          Serializers serializers, UploadCompleteResponseStatusEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  UploadCompleteResponseStatusEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      UploadCompleteResponseStatusEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$UploadCompleteResponse extends UploadCompleteResponse {
  @override
  final String assetId;
  @override
  final UploadCompleteResponseStatusEnum status;
  @override
  final bool? verificationQueued;

  factory _$UploadCompleteResponse(
          [void Function(UploadCompleteResponseBuilder)? updates]) =>
      (UploadCompleteResponseBuilder()..update(updates))._build();

  _$UploadCompleteResponse._(
      {required this.assetId, required this.status, this.verificationQueued})
      : super._();
  @override
  UploadCompleteResponse rebuild(
          void Function(UploadCompleteResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  UploadCompleteResponseBuilder toBuilder() =>
      UploadCompleteResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is UploadCompleteResponse &&
        assetId == other.assetId &&
        status == other.status &&
        verificationQueued == other.verificationQueued;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, assetId.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, verificationQueued.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'UploadCompleteResponse')
          ..add('assetId', assetId)
          ..add('status', status)
          ..add('verificationQueued', verificationQueued))
        .toString();
  }
}

class UploadCompleteResponseBuilder
    implements Builder<UploadCompleteResponse, UploadCompleteResponseBuilder> {
  _$UploadCompleteResponse? _$v;

  String? _assetId;
  String? get assetId => _$this._assetId;
  set assetId(String? assetId) => _$this._assetId = assetId;

  UploadCompleteResponseStatusEnum? _status;
  UploadCompleteResponseStatusEnum? get status => _$this._status;
  set status(UploadCompleteResponseStatusEnum? status) =>
      _$this._status = status;

  bool? _verificationQueued;
  bool? get verificationQueued => _$this._verificationQueued;
  set verificationQueued(bool? verificationQueued) =>
      _$this._verificationQueued = verificationQueued;

  UploadCompleteResponseBuilder() {
    UploadCompleteResponse._defaults(this);
  }

  UploadCompleteResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _assetId = $v.assetId;
      _status = $v.status;
      _verificationQueued = $v.verificationQueued;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(UploadCompleteResponse other) {
    _$v = other as _$UploadCompleteResponse;
  }

  @override
  void update(void Function(UploadCompleteResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  UploadCompleteResponse build() => _build();

  _$UploadCompleteResponse _build() {
    final _$result = _$v ??
        _$UploadCompleteResponse._(
          assetId: BuiltValueNullFieldError.checkNotNull(
              assetId, r'UploadCompleteResponse', 'assetId'),
          status: BuiltValueNullFieldError.checkNotNull(
              status, r'UploadCompleteResponse', 'status'),
          verificationQueued: verificationQueued,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
