// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ticket_context_meta.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$TicketContextMeta extends TicketContextMeta {
  @override
  final String? appVersion;
  @override
  final String? device;
  @override
  final String? lastJobId;

  factory _$TicketContextMeta(
          [void Function(TicketContextMetaBuilder)? updates]) =>
      (TicketContextMetaBuilder()..update(updates))._build();

  _$TicketContextMeta._({this.appVersion, this.device, this.lastJobId})
      : super._();
  @override
  TicketContextMeta rebuild(void Function(TicketContextMetaBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TicketContextMetaBuilder toBuilder() =>
      TicketContextMetaBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TicketContextMeta &&
        appVersion == other.appVersion &&
        device == other.device &&
        lastJobId == other.lastJobId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, appVersion.hashCode);
    _$hash = $jc(_$hash, device.hashCode);
    _$hash = $jc(_$hash, lastJobId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'TicketContextMeta')
          ..add('appVersion', appVersion)
          ..add('device', device)
          ..add('lastJobId', lastJobId))
        .toString();
  }
}

class TicketContextMetaBuilder
    implements Builder<TicketContextMeta, TicketContextMetaBuilder> {
  _$TicketContextMeta? _$v;

  String? _appVersion;
  String? get appVersion => _$this._appVersion;
  set appVersion(String? appVersion) => _$this._appVersion = appVersion;

  String? _device;
  String? get device => _$this._device;
  set device(String? device) => _$this._device = device;

  String? _lastJobId;
  String? get lastJobId => _$this._lastJobId;
  set lastJobId(String? lastJobId) => _$this._lastJobId = lastJobId;

  TicketContextMetaBuilder() {
    TicketContextMeta._defaults(this);
  }

  TicketContextMetaBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _appVersion = $v.appVersion;
      _device = $v.device;
      _lastJobId = $v.lastJobId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TicketContextMeta other) {
    _$v = other as _$TicketContextMeta;
  }

  @override
  void update(void Function(TicketContextMetaBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TicketContextMeta build() => _build();

  _$TicketContextMeta _build() {
    final _$result = _$v ??
        _$TicketContextMeta._(
          appVersion: appVersion,
          device: device,
          lastJobId: lastJobId,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
