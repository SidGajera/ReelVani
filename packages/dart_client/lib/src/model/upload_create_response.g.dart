// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'upload_create_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$UploadCreateResponse extends UploadCreateResponse {
  @override
  final String assetId;
  @override
  final int expiresInSeconds;
  @override
  final int partSizeBytes;
  @override
  final BuiltList<PresignedPartSchema> parts;
  @override
  final String storageKey;
  @override
  final String uploadId;

  factory _$UploadCreateResponse(
          [void Function(UploadCreateResponseBuilder)? updates]) =>
      (UploadCreateResponseBuilder()..update(updates))._build();

  _$UploadCreateResponse._(
      {required this.assetId,
      required this.expiresInSeconds,
      required this.partSizeBytes,
      required this.parts,
      required this.storageKey,
      required this.uploadId})
      : super._();
  @override
  UploadCreateResponse rebuild(
          void Function(UploadCreateResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  UploadCreateResponseBuilder toBuilder() =>
      UploadCreateResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is UploadCreateResponse &&
        assetId == other.assetId &&
        expiresInSeconds == other.expiresInSeconds &&
        partSizeBytes == other.partSizeBytes &&
        parts == other.parts &&
        storageKey == other.storageKey &&
        uploadId == other.uploadId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, assetId.hashCode);
    _$hash = $jc(_$hash, expiresInSeconds.hashCode);
    _$hash = $jc(_$hash, partSizeBytes.hashCode);
    _$hash = $jc(_$hash, parts.hashCode);
    _$hash = $jc(_$hash, storageKey.hashCode);
    _$hash = $jc(_$hash, uploadId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'UploadCreateResponse')
          ..add('assetId', assetId)
          ..add('expiresInSeconds', expiresInSeconds)
          ..add('partSizeBytes', partSizeBytes)
          ..add('parts', parts)
          ..add('storageKey', storageKey)
          ..add('uploadId', uploadId))
        .toString();
  }
}

class UploadCreateResponseBuilder
    implements Builder<UploadCreateResponse, UploadCreateResponseBuilder> {
  _$UploadCreateResponse? _$v;

  String? _assetId;
  String? get assetId => _$this._assetId;
  set assetId(String? assetId) => _$this._assetId = assetId;

  int? _expiresInSeconds;
  int? get expiresInSeconds => _$this._expiresInSeconds;
  set expiresInSeconds(int? expiresInSeconds) =>
      _$this._expiresInSeconds = expiresInSeconds;

  int? _partSizeBytes;
  int? get partSizeBytes => _$this._partSizeBytes;
  set partSizeBytes(int? partSizeBytes) =>
      _$this._partSizeBytes = partSizeBytes;

  ListBuilder<PresignedPartSchema>? _parts;
  ListBuilder<PresignedPartSchema> get parts =>
      _$this._parts ??= ListBuilder<PresignedPartSchema>();
  set parts(ListBuilder<PresignedPartSchema>? parts) => _$this._parts = parts;

  String? _storageKey;
  String? get storageKey => _$this._storageKey;
  set storageKey(String? storageKey) => _$this._storageKey = storageKey;

  String? _uploadId;
  String? get uploadId => _$this._uploadId;
  set uploadId(String? uploadId) => _$this._uploadId = uploadId;

  UploadCreateResponseBuilder() {
    UploadCreateResponse._defaults(this);
  }

  UploadCreateResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _assetId = $v.assetId;
      _expiresInSeconds = $v.expiresInSeconds;
      _partSizeBytes = $v.partSizeBytes;
      _parts = $v.parts.toBuilder();
      _storageKey = $v.storageKey;
      _uploadId = $v.uploadId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(UploadCreateResponse other) {
    _$v = other as _$UploadCreateResponse;
  }

  @override
  void update(void Function(UploadCreateResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  UploadCreateResponse build() => _build();

  _$UploadCreateResponse _build() {
    _$UploadCreateResponse _$result;
    try {
      _$result = _$v ??
          _$UploadCreateResponse._(
            assetId: BuiltValueNullFieldError.checkNotNull(
                assetId, r'UploadCreateResponse', 'assetId'),
            expiresInSeconds: BuiltValueNullFieldError.checkNotNull(
                expiresInSeconds, r'UploadCreateResponse', 'expiresInSeconds'),
            partSizeBytes: BuiltValueNullFieldError.checkNotNull(
                partSizeBytes, r'UploadCreateResponse', 'partSizeBytes'),
            parts: parts.build(),
            storageKey: BuiltValueNullFieldError.checkNotNull(
                storageKey, r'UploadCreateResponse', 'storageKey'),
            uploadId: BuiltValueNullFieldError.checkNotNull(
                uploadId, r'UploadCreateResponse', 'uploadId'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'parts';
        parts.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'UploadCreateResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
