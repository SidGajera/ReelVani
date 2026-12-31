// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'music_policy_check_body.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$MusicPolicyCheckBody extends MusicPolicyCheckBody {
  @override
  final String? licenceId;

  factory _$MusicPolicyCheckBody(
          [void Function(MusicPolicyCheckBodyBuilder)? updates]) =>
      (MusicPolicyCheckBodyBuilder()..update(updates))._build();

  _$MusicPolicyCheckBody._({this.licenceId}) : super._();
  @override
  MusicPolicyCheckBody rebuild(
          void Function(MusicPolicyCheckBodyBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MusicPolicyCheckBodyBuilder toBuilder() =>
      MusicPolicyCheckBodyBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MusicPolicyCheckBody && licenceId == other.licenceId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, licenceId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MusicPolicyCheckBody')
          ..add('licenceId', licenceId))
        .toString();
  }
}

class MusicPolicyCheckBodyBuilder
    implements Builder<MusicPolicyCheckBody, MusicPolicyCheckBodyBuilder> {
  _$MusicPolicyCheckBody? _$v;

  String? _licenceId;
  String? get licenceId => _$this._licenceId;
  set licenceId(String? licenceId) => _$this._licenceId = licenceId;

  MusicPolicyCheckBodyBuilder() {
    MusicPolicyCheckBody._defaults(this);
  }

  MusicPolicyCheckBodyBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _licenceId = $v.licenceId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MusicPolicyCheckBody other) {
    _$v = other as _$MusicPolicyCheckBody;
  }

  @override
  void update(void Function(MusicPolicyCheckBodyBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MusicPolicyCheckBody build() => _build();

  _$MusicPolicyCheckBody _build() {
    final _$result = _$v ??
        _$MusicPolicyCheckBody._(
          licenceId: licenceId,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
