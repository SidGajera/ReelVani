// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_config_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AppConfigResponse extends AppConfigResponse {
  @override
  final String latestAppVersion;
  @override
  final bool maintenance;
  @override
  final String message;
  @override
  final String minAppVersion;
  @override
  final String updateUrl;

  factory _$AppConfigResponse(
          [void Function(AppConfigResponseBuilder)? updates]) =>
      (AppConfigResponseBuilder()..update(updates))._build();

  _$AppConfigResponse._(
      {required this.latestAppVersion,
      required this.maintenance,
      required this.message,
      required this.minAppVersion,
      required this.updateUrl})
      : super._();
  @override
  AppConfigResponse rebuild(void Function(AppConfigResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AppConfigResponseBuilder toBuilder() =>
      AppConfigResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AppConfigResponse &&
        latestAppVersion == other.latestAppVersion &&
        maintenance == other.maintenance &&
        message == other.message &&
        minAppVersion == other.minAppVersion &&
        updateUrl == other.updateUrl;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, latestAppVersion.hashCode);
    _$hash = $jc(_$hash, maintenance.hashCode);
    _$hash = $jc(_$hash, message.hashCode);
    _$hash = $jc(_$hash, minAppVersion.hashCode);
    _$hash = $jc(_$hash, updateUrl.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AppConfigResponse')
          ..add('latestAppVersion', latestAppVersion)
          ..add('maintenance', maintenance)
          ..add('message', message)
          ..add('minAppVersion', minAppVersion)
          ..add('updateUrl', updateUrl))
        .toString();
  }
}

class AppConfigResponseBuilder
    implements Builder<AppConfigResponse, AppConfigResponseBuilder> {
  _$AppConfigResponse? _$v;

  String? _latestAppVersion;
  String? get latestAppVersion => _$this._latestAppVersion;
  set latestAppVersion(String? latestAppVersion) =>
      _$this._latestAppVersion = latestAppVersion;

  bool? _maintenance;
  bool? get maintenance => _$this._maintenance;
  set maintenance(bool? maintenance) => _$this._maintenance = maintenance;

  String? _message;
  String? get message => _$this._message;
  set message(String? message) => _$this._message = message;

  String? _minAppVersion;
  String? get minAppVersion => _$this._minAppVersion;
  set minAppVersion(String? minAppVersion) =>
      _$this._minAppVersion = minAppVersion;

  String? _updateUrl;
  String? get updateUrl => _$this._updateUrl;
  set updateUrl(String? updateUrl) => _$this._updateUrl = updateUrl;

  AppConfigResponseBuilder() {
    AppConfigResponse._defaults(this);
  }

  AppConfigResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _latestAppVersion = $v.latestAppVersion;
      _maintenance = $v.maintenance;
      _message = $v.message;
      _minAppVersion = $v.minAppVersion;
      _updateUrl = $v.updateUrl;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AppConfigResponse other) {
    _$v = other as _$AppConfigResponse;
  }

  @override
  void update(void Function(AppConfigResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AppConfigResponse build() => _build();

  _$AppConfigResponse _build() {
    final _$result = _$v ??
        _$AppConfigResponse._(
          latestAppVersion: BuiltValueNullFieldError.checkNotNull(
              latestAppVersion, r'AppConfigResponse', 'latestAppVersion'),
          maintenance: BuiltValueNullFieldError.checkNotNull(
              maintenance, r'AppConfigResponse', 'maintenance'),
          message: BuiltValueNullFieldError.checkNotNull(
              message, r'AppConfigResponse', 'message'),
          minAppVersion: BuiltValueNullFieldError.checkNotNull(
              minAppVersion, r'AppConfigResponse', 'minAppVersion'),
          updateUrl: BuiltValueNullFieldError.checkNotNull(
              updateUrl, r'AppConfigResponse', 'updateUrl'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
