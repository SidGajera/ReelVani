// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'policy_check_request_body.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PolicyCheckRequestBody extends PolicyCheckRequestBody {
  @override
  final bool? hasOrganicProof;
  @override
  final String? musicLicenceId;
  @override
  final String? transcriptText;

  factory _$PolicyCheckRequestBody(
          [void Function(PolicyCheckRequestBodyBuilder)? updates]) =>
      (PolicyCheckRequestBodyBuilder()..update(updates))._build();

  _$PolicyCheckRequestBody._(
      {this.hasOrganicProof, this.musicLicenceId, this.transcriptText})
      : super._();
  @override
  PolicyCheckRequestBody rebuild(
          void Function(PolicyCheckRequestBodyBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PolicyCheckRequestBodyBuilder toBuilder() =>
      PolicyCheckRequestBodyBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PolicyCheckRequestBody &&
        hasOrganicProof == other.hasOrganicProof &&
        musicLicenceId == other.musicLicenceId &&
        transcriptText == other.transcriptText;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, hasOrganicProof.hashCode);
    _$hash = $jc(_$hash, musicLicenceId.hashCode);
    _$hash = $jc(_$hash, transcriptText.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PolicyCheckRequestBody')
          ..add('hasOrganicProof', hasOrganicProof)
          ..add('musicLicenceId', musicLicenceId)
          ..add('transcriptText', transcriptText))
        .toString();
  }
}

class PolicyCheckRequestBodyBuilder
    implements Builder<PolicyCheckRequestBody, PolicyCheckRequestBodyBuilder> {
  _$PolicyCheckRequestBody? _$v;

  bool? _hasOrganicProof;
  bool? get hasOrganicProof => _$this._hasOrganicProof;
  set hasOrganicProof(bool? hasOrganicProof) =>
      _$this._hasOrganicProof = hasOrganicProof;

  String? _musicLicenceId;
  String? get musicLicenceId => _$this._musicLicenceId;
  set musicLicenceId(String? musicLicenceId) =>
      _$this._musicLicenceId = musicLicenceId;

  String? _transcriptText;
  String? get transcriptText => _$this._transcriptText;
  set transcriptText(String? transcriptText) =>
      _$this._transcriptText = transcriptText;

  PolicyCheckRequestBodyBuilder() {
    PolicyCheckRequestBody._defaults(this);
  }

  PolicyCheckRequestBodyBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _hasOrganicProof = $v.hasOrganicProof;
      _musicLicenceId = $v.musicLicenceId;
      _transcriptText = $v.transcriptText;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PolicyCheckRequestBody other) {
    _$v = other as _$PolicyCheckRequestBody;
  }

  @override
  void update(void Function(PolicyCheckRequestBodyBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PolicyCheckRequestBody build() => _build();

  _$PolicyCheckRequestBody _build() {
    final _$result = _$v ??
        _$PolicyCheckRequestBody._(
          hasOrganicProof: hasOrganicProof,
          musicLicenceId: musicLicenceId,
          transcriptText: transcriptText,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
