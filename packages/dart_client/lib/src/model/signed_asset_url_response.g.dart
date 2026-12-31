// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'signed_asset_url_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SignedAssetUrlResponse extends SignedAssetUrlResponse {
  @override
  final String assetId;
  @override
  final String cacheControl;
  @override
  final int expiresInSeconds;
  @override
  final String url;

  factory _$SignedAssetUrlResponse(
          [void Function(SignedAssetUrlResponseBuilder)? updates]) =>
      (SignedAssetUrlResponseBuilder()..update(updates))._build();

  _$SignedAssetUrlResponse._(
      {required this.assetId,
      required this.cacheControl,
      required this.expiresInSeconds,
      required this.url})
      : super._();
  @override
  SignedAssetUrlResponse rebuild(
          void Function(SignedAssetUrlResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SignedAssetUrlResponseBuilder toBuilder() =>
      SignedAssetUrlResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SignedAssetUrlResponse &&
        assetId == other.assetId &&
        cacheControl == other.cacheControl &&
        expiresInSeconds == other.expiresInSeconds &&
        url == other.url;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, assetId.hashCode);
    _$hash = $jc(_$hash, cacheControl.hashCode);
    _$hash = $jc(_$hash, expiresInSeconds.hashCode);
    _$hash = $jc(_$hash, url.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SignedAssetUrlResponse')
          ..add('assetId', assetId)
          ..add('cacheControl', cacheControl)
          ..add('expiresInSeconds', expiresInSeconds)
          ..add('url', url))
        .toString();
  }
}

class SignedAssetUrlResponseBuilder
    implements Builder<SignedAssetUrlResponse, SignedAssetUrlResponseBuilder> {
  _$SignedAssetUrlResponse? _$v;

  String? _assetId;
  String? get assetId => _$this._assetId;
  set assetId(String? assetId) => _$this._assetId = assetId;

  String? _cacheControl;
  String? get cacheControl => _$this._cacheControl;
  set cacheControl(String? cacheControl) => _$this._cacheControl = cacheControl;

  int? _expiresInSeconds;
  int? get expiresInSeconds => _$this._expiresInSeconds;
  set expiresInSeconds(int? expiresInSeconds) =>
      _$this._expiresInSeconds = expiresInSeconds;

  String? _url;
  String? get url => _$this._url;
  set url(String? url) => _$this._url = url;

  SignedAssetUrlResponseBuilder() {
    SignedAssetUrlResponse._defaults(this);
  }

  SignedAssetUrlResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _assetId = $v.assetId;
      _cacheControl = $v.cacheControl;
      _expiresInSeconds = $v.expiresInSeconds;
      _url = $v.url;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SignedAssetUrlResponse other) {
    _$v = other as _$SignedAssetUrlResponse;
  }

  @override
  void update(void Function(SignedAssetUrlResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SignedAssetUrlResponse build() => _build();

  _$SignedAssetUrlResponse _build() {
    final _$result = _$v ??
        _$SignedAssetUrlResponse._(
          assetId: BuiltValueNullFieldError.checkNotNull(
              assetId, r'SignedAssetUrlResponse', 'assetId'),
          cacheControl: BuiltValueNullFieldError.checkNotNull(
              cacheControl, r'SignedAssetUrlResponse', 'cacheControl'),
          expiresInSeconds: BuiltValueNullFieldError.checkNotNull(
              expiresInSeconds, r'SignedAssetUrlResponse', 'expiresInSeconds'),
          url: BuiltValueNullFieldError.checkNotNull(
              url, r'SignedAssetUrlResponse', 'url'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
