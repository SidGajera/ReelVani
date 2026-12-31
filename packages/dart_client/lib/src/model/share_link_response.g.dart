// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'share_link_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ShareLinkResponse extends ShareLinkResponse {
  @override
  final String assetId;
  @override
  final int? expiresInSeconds;
  @override
  final String? reassurance;
  @override
  final String shareUrl;

  factory _$ShareLinkResponse(
          [void Function(ShareLinkResponseBuilder)? updates]) =>
      (ShareLinkResponseBuilder()..update(updates))._build();

  _$ShareLinkResponse._(
      {required this.assetId,
      this.expiresInSeconds,
      this.reassurance,
      required this.shareUrl})
      : super._();
  @override
  ShareLinkResponse rebuild(void Function(ShareLinkResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ShareLinkResponseBuilder toBuilder() =>
      ShareLinkResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ShareLinkResponse &&
        assetId == other.assetId &&
        expiresInSeconds == other.expiresInSeconds &&
        reassurance == other.reassurance &&
        shareUrl == other.shareUrl;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, assetId.hashCode);
    _$hash = $jc(_$hash, expiresInSeconds.hashCode);
    _$hash = $jc(_$hash, reassurance.hashCode);
    _$hash = $jc(_$hash, shareUrl.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ShareLinkResponse')
          ..add('assetId', assetId)
          ..add('expiresInSeconds', expiresInSeconds)
          ..add('reassurance', reassurance)
          ..add('shareUrl', shareUrl))
        .toString();
  }
}

class ShareLinkResponseBuilder
    implements Builder<ShareLinkResponse, ShareLinkResponseBuilder> {
  _$ShareLinkResponse? _$v;

  String? _assetId;
  String? get assetId => _$this._assetId;
  set assetId(String? assetId) => _$this._assetId = assetId;

  int? _expiresInSeconds;
  int? get expiresInSeconds => _$this._expiresInSeconds;
  set expiresInSeconds(int? expiresInSeconds) =>
      _$this._expiresInSeconds = expiresInSeconds;

  String? _reassurance;
  String? get reassurance => _$this._reassurance;
  set reassurance(String? reassurance) => _$this._reassurance = reassurance;

  String? _shareUrl;
  String? get shareUrl => _$this._shareUrl;
  set shareUrl(String? shareUrl) => _$this._shareUrl = shareUrl;

  ShareLinkResponseBuilder() {
    ShareLinkResponse._defaults(this);
  }

  ShareLinkResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _assetId = $v.assetId;
      _expiresInSeconds = $v.expiresInSeconds;
      _reassurance = $v.reassurance;
      _shareUrl = $v.shareUrl;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ShareLinkResponse other) {
    _$v = other as _$ShareLinkResponse;
  }

  @override
  void update(void Function(ShareLinkResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ShareLinkResponse build() => _build();

  _$ShareLinkResponse _build() {
    final _$result = _$v ??
        _$ShareLinkResponse._(
          assetId: BuiltValueNullFieldError.checkNotNull(
              assetId, r'ShareLinkResponse', 'assetId'),
          expiresInSeconds: expiresInSeconds,
          reassurance: reassurance,
          shareUrl: BuiltValueNullFieldError.checkNotNull(
              shareUrl, r'ShareLinkResponse', 'shareUrl'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
