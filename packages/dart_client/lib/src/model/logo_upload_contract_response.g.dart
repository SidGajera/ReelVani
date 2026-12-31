// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'logo_upload_contract_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$LogoUploadContractResponse extends LogoUploadContractResponse {
  @override
  final String assetId;
  @override
  final String brandTintHex;
  @override
  final int expiresInSeconds;
  @override
  final String uploadUrl;

  factory _$LogoUploadContractResponse(
          [void Function(LogoUploadContractResponseBuilder)? updates]) =>
      (LogoUploadContractResponseBuilder()..update(updates))._build();

  _$LogoUploadContractResponse._(
      {required this.assetId,
      required this.brandTintHex,
      required this.expiresInSeconds,
      required this.uploadUrl})
      : super._();
  @override
  LogoUploadContractResponse rebuild(
          void Function(LogoUploadContractResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  LogoUploadContractResponseBuilder toBuilder() =>
      LogoUploadContractResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is LogoUploadContractResponse &&
        assetId == other.assetId &&
        brandTintHex == other.brandTintHex &&
        expiresInSeconds == other.expiresInSeconds &&
        uploadUrl == other.uploadUrl;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, assetId.hashCode);
    _$hash = $jc(_$hash, brandTintHex.hashCode);
    _$hash = $jc(_$hash, expiresInSeconds.hashCode);
    _$hash = $jc(_$hash, uploadUrl.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'LogoUploadContractResponse')
          ..add('assetId', assetId)
          ..add('brandTintHex', brandTintHex)
          ..add('expiresInSeconds', expiresInSeconds)
          ..add('uploadUrl', uploadUrl))
        .toString();
  }
}

class LogoUploadContractResponseBuilder
    implements
        Builder<LogoUploadContractResponse, LogoUploadContractResponseBuilder> {
  _$LogoUploadContractResponse? _$v;

  String? _assetId;
  String? get assetId => _$this._assetId;
  set assetId(String? assetId) => _$this._assetId = assetId;

  String? _brandTintHex;
  String? get brandTintHex => _$this._brandTintHex;
  set brandTintHex(String? brandTintHex) => _$this._brandTintHex = brandTintHex;

  int? _expiresInSeconds;
  int? get expiresInSeconds => _$this._expiresInSeconds;
  set expiresInSeconds(int? expiresInSeconds) =>
      _$this._expiresInSeconds = expiresInSeconds;

  String? _uploadUrl;
  String? get uploadUrl => _$this._uploadUrl;
  set uploadUrl(String? uploadUrl) => _$this._uploadUrl = uploadUrl;

  LogoUploadContractResponseBuilder() {
    LogoUploadContractResponse._defaults(this);
  }

  LogoUploadContractResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _assetId = $v.assetId;
      _brandTintHex = $v.brandTintHex;
      _expiresInSeconds = $v.expiresInSeconds;
      _uploadUrl = $v.uploadUrl;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(LogoUploadContractResponse other) {
    _$v = other as _$LogoUploadContractResponse;
  }

  @override
  void update(void Function(LogoUploadContractResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  LogoUploadContractResponse build() => _build();

  _$LogoUploadContractResponse _build() {
    final _$result = _$v ??
        _$LogoUploadContractResponse._(
          assetId: BuiltValueNullFieldError.checkNotNull(
              assetId, r'LogoUploadContractResponse', 'assetId'),
          brandTintHex: BuiltValueNullFieldError.checkNotNull(
              brandTintHex, r'LogoUploadContractResponse', 'brandTintHex'),
          expiresInSeconds: BuiltValueNullFieldError.checkNotNull(
              expiresInSeconds,
              r'LogoUploadContractResponse',
              'expiresInSeconds'),
          uploadUrl: BuiltValueNullFieldError.checkNotNull(
              uploadUrl, r'LogoUploadContractResponse', 'uploadUrl'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
