// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'business_export_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$BusinessExportResponse extends BusinessExportResponse {
  @override
  final String businessId;
  @override
  final String downloadUrl;
  @override
  final int expiresInSeconds;
  @override
  final String exportId;
  @override
  final String? reassurance;
  @override
  final String state;
  @override
  final String storageKey;

  factory _$BusinessExportResponse(
          [void Function(BusinessExportResponseBuilder)? updates]) =>
      (BusinessExportResponseBuilder()..update(updates))._build();

  _$BusinessExportResponse._(
      {required this.businessId,
      required this.downloadUrl,
      required this.expiresInSeconds,
      required this.exportId,
      this.reassurance,
      required this.state,
      required this.storageKey})
      : super._();
  @override
  BusinessExportResponse rebuild(
          void Function(BusinessExportResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  BusinessExportResponseBuilder toBuilder() =>
      BusinessExportResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is BusinessExportResponse &&
        businessId == other.businessId &&
        downloadUrl == other.downloadUrl &&
        expiresInSeconds == other.expiresInSeconds &&
        exportId == other.exportId &&
        reassurance == other.reassurance &&
        state == other.state &&
        storageKey == other.storageKey;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, businessId.hashCode);
    _$hash = $jc(_$hash, downloadUrl.hashCode);
    _$hash = $jc(_$hash, expiresInSeconds.hashCode);
    _$hash = $jc(_$hash, exportId.hashCode);
    _$hash = $jc(_$hash, reassurance.hashCode);
    _$hash = $jc(_$hash, state.hashCode);
    _$hash = $jc(_$hash, storageKey.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'BusinessExportResponse')
          ..add('businessId', businessId)
          ..add('downloadUrl', downloadUrl)
          ..add('expiresInSeconds', expiresInSeconds)
          ..add('exportId', exportId)
          ..add('reassurance', reassurance)
          ..add('state', state)
          ..add('storageKey', storageKey))
        .toString();
  }
}

class BusinessExportResponseBuilder
    implements Builder<BusinessExportResponse, BusinessExportResponseBuilder> {
  _$BusinessExportResponse? _$v;

  String? _businessId;
  String? get businessId => _$this._businessId;
  set businessId(String? businessId) => _$this._businessId = businessId;

  String? _downloadUrl;
  String? get downloadUrl => _$this._downloadUrl;
  set downloadUrl(String? downloadUrl) => _$this._downloadUrl = downloadUrl;

  int? _expiresInSeconds;
  int? get expiresInSeconds => _$this._expiresInSeconds;
  set expiresInSeconds(int? expiresInSeconds) =>
      _$this._expiresInSeconds = expiresInSeconds;

  String? _exportId;
  String? get exportId => _$this._exportId;
  set exportId(String? exportId) => _$this._exportId = exportId;

  String? _reassurance;
  String? get reassurance => _$this._reassurance;
  set reassurance(String? reassurance) => _$this._reassurance = reassurance;

  String? _state;
  String? get state => _$this._state;
  set state(String? state) => _$this._state = state;

  String? _storageKey;
  String? get storageKey => _$this._storageKey;
  set storageKey(String? storageKey) => _$this._storageKey = storageKey;

  BusinessExportResponseBuilder() {
    BusinessExportResponse._defaults(this);
  }

  BusinessExportResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _businessId = $v.businessId;
      _downloadUrl = $v.downloadUrl;
      _expiresInSeconds = $v.expiresInSeconds;
      _exportId = $v.exportId;
      _reassurance = $v.reassurance;
      _state = $v.state;
      _storageKey = $v.storageKey;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(BusinessExportResponse other) {
    _$v = other as _$BusinessExportResponse;
  }

  @override
  void update(void Function(BusinessExportResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  BusinessExportResponse build() => _build();

  _$BusinessExportResponse _build() {
    final _$result = _$v ??
        _$BusinessExportResponse._(
          businessId: BuiltValueNullFieldError.checkNotNull(
              businessId, r'BusinessExportResponse', 'businessId'),
          downloadUrl: BuiltValueNullFieldError.checkNotNull(
              downloadUrl, r'BusinessExportResponse', 'downloadUrl'),
          expiresInSeconds: BuiltValueNullFieldError.checkNotNull(
              expiresInSeconds, r'BusinessExportResponse', 'expiresInSeconds'),
          exportId: BuiltValueNullFieldError.checkNotNull(
              exportId, r'BusinessExportResponse', 'exportId'),
          reassurance: reassurance,
          state: BuiltValueNullFieldError.checkNotNull(
              state, r'BusinessExportResponse', 'state'),
          storageKey: BuiltValueNullFieldError.checkNotNull(
              storageKey, r'BusinessExportResponse', 'storageKey'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
