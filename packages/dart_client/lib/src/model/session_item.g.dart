// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_item.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SessionItem extends SessionItem {
  @override
  final String? appVersion;
  @override
  final DateTime createdAt;
  @override
  final String? device;
  @override
  final String? deviceId;
  @override
  final DateTime expiresAt;
  @override
  final String familyId;
  @override
  final String id;
  @override
  final DateTime? lastSeenAt;
  @override
  final String? platform;

  factory _$SessionItem([void Function(SessionItemBuilder)? updates]) =>
      (SessionItemBuilder()..update(updates))._build();

  _$SessionItem._(
      {this.appVersion,
      required this.createdAt,
      this.device,
      this.deviceId,
      required this.expiresAt,
      required this.familyId,
      required this.id,
      this.lastSeenAt,
      this.platform})
      : super._();
  @override
  SessionItem rebuild(void Function(SessionItemBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SessionItemBuilder toBuilder() => SessionItemBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SessionItem &&
        appVersion == other.appVersion &&
        createdAt == other.createdAt &&
        device == other.device &&
        deviceId == other.deviceId &&
        expiresAt == other.expiresAt &&
        familyId == other.familyId &&
        id == other.id &&
        lastSeenAt == other.lastSeenAt &&
        platform == other.platform;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, appVersion.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, device.hashCode);
    _$hash = $jc(_$hash, deviceId.hashCode);
    _$hash = $jc(_$hash, expiresAt.hashCode);
    _$hash = $jc(_$hash, familyId.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, lastSeenAt.hashCode);
    _$hash = $jc(_$hash, platform.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SessionItem')
          ..add('appVersion', appVersion)
          ..add('createdAt', createdAt)
          ..add('device', device)
          ..add('deviceId', deviceId)
          ..add('expiresAt', expiresAt)
          ..add('familyId', familyId)
          ..add('id', id)
          ..add('lastSeenAt', lastSeenAt)
          ..add('platform', platform))
        .toString();
  }
}

class SessionItemBuilder implements Builder<SessionItem, SessionItemBuilder> {
  _$SessionItem? _$v;

  String? _appVersion;
  String? get appVersion => _$this._appVersion;
  set appVersion(String? appVersion) => _$this._appVersion = appVersion;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  String? _device;
  String? get device => _$this._device;
  set device(String? device) => _$this._device = device;

  String? _deviceId;
  String? get deviceId => _$this._deviceId;
  set deviceId(String? deviceId) => _$this._deviceId = deviceId;

  DateTime? _expiresAt;
  DateTime? get expiresAt => _$this._expiresAt;
  set expiresAt(DateTime? expiresAt) => _$this._expiresAt = expiresAt;

  String? _familyId;
  String? get familyId => _$this._familyId;
  set familyId(String? familyId) => _$this._familyId = familyId;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  DateTime? _lastSeenAt;
  DateTime? get lastSeenAt => _$this._lastSeenAt;
  set lastSeenAt(DateTime? lastSeenAt) => _$this._lastSeenAt = lastSeenAt;

  String? _platform;
  String? get platform => _$this._platform;
  set platform(String? platform) => _$this._platform = platform;

  SessionItemBuilder() {
    SessionItem._defaults(this);
  }

  SessionItemBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _appVersion = $v.appVersion;
      _createdAt = $v.createdAt;
      _device = $v.device;
      _deviceId = $v.deviceId;
      _expiresAt = $v.expiresAt;
      _familyId = $v.familyId;
      _id = $v.id;
      _lastSeenAt = $v.lastSeenAt;
      _platform = $v.platform;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SessionItem other) {
    _$v = other as _$SessionItem;
  }

  @override
  void update(void Function(SessionItemBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SessionItem build() => _build();

  _$SessionItem _build() {
    final _$result = _$v ??
        _$SessionItem._(
          appVersion: appVersion,
          createdAt: BuiltValueNullFieldError.checkNotNull(
              createdAt, r'SessionItem', 'createdAt'),
          device: device,
          deviceId: deviceId,
          expiresAt: BuiltValueNullFieldError.checkNotNull(
              expiresAt, r'SessionItem', 'expiresAt'),
          familyId: BuiltValueNullFieldError.checkNotNull(
              familyId, r'SessionItem', 'familyId'),
          id: BuiltValueNullFieldError.checkNotNull(id, r'SessionItem', 'id'),
          lastSeenAt: lastSeenAt,
          platform: platform,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
