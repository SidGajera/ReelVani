// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'overlay_track.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const OverlayTrackLogoPositionEnum _$overlayTrackLogoPositionEnum_topLeft =
    const OverlayTrackLogoPositionEnum._('topLeft');
const OverlayTrackLogoPositionEnum _$overlayTrackLogoPositionEnum_topRight =
    const OverlayTrackLogoPositionEnum._('topRight');
const OverlayTrackLogoPositionEnum _$overlayTrackLogoPositionEnum_bottomLeft =
    const OverlayTrackLogoPositionEnum._('bottomLeft');
const OverlayTrackLogoPositionEnum _$overlayTrackLogoPositionEnum_bottomRight =
    const OverlayTrackLogoPositionEnum._('bottomRight');
const OverlayTrackLogoPositionEnum _$overlayTrackLogoPositionEnum_none =
    const OverlayTrackLogoPositionEnum._('none');

OverlayTrackLogoPositionEnum _$overlayTrackLogoPositionEnumValueOf(
    String name) {
  switch (name) {
    case 'topLeft':
      return _$overlayTrackLogoPositionEnum_topLeft;
    case 'topRight':
      return _$overlayTrackLogoPositionEnum_topRight;
    case 'bottomLeft':
      return _$overlayTrackLogoPositionEnum_bottomLeft;
    case 'bottomRight':
      return _$overlayTrackLogoPositionEnum_bottomRight;
    case 'none':
      return _$overlayTrackLogoPositionEnum_none;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<OverlayTrackLogoPositionEnum>
    _$overlayTrackLogoPositionEnumValues =
    BuiltSet<OverlayTrackLogoPositionEnum>(const <OverlayTrackLogoPositionEnum>[
  _$overlayTrackLogoPositionEnum_topLeft,
  _$overlayTrackLogoPositionEnum_topRight,
  _$overlayTrackLogoPositionEnum_bottomLeft,
  _$overlayTrackLogoPositionEnum_bottomRight,
  _$overlayTrackLogoPositionEnum_none,
]);

Serializer<OverlayTrackLogoPositionEnum>
    _$overlayTrackLogoPositionEnumSerializer =
    _$OverlayTrackLogoPositionEnumSerializer();

class _$OverlayTrackLogoPositionEnumSerializer
    implements PrimitiveSerializer<OverlayTrackLogoPositionEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'topLeft': 'top_left',
    'topRight': 'top_right',
    'bottomLeft': 'bottom_left',
    'bottomRight': 'bottom_right',
    'none': 'none',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'top_left': 'topLeft',
    'top_right': 'topRight',
    'bottom_left': 'bottomLeft',
    'bottom_right': 'bottomRight',
    'none': 'none',
  };

  @override
  final Iterable<Type> types = const <Type>[OverlayTrackLogoPositionEnum];
  @override
  final String wireName = 'OverlayTrackLogoPositionEnum';

  @override
  Object serialize(Serializers serializers, OverlayTrackLogoPositionEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  OverlayTrackLogoPositionEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      OverlayTrackLogoPositionEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$OverlayTrack extends OverlayTrack {
  @override
  final String? logoAssetId;
  @override
  final OverlayTrackLogoPositionEnum? logoPosition;
  @override
  final TailoredForMark? tailoredForMark;

  factory _$OverlayTrack([void Function(OverlayTrackBuilder)? updates]) =>
      (OverlayTrackBuilder()..update(updates))._build();

  _$OverlayTrack._({this.logoAssetId, this.logoPosition, this.tailoredForMark})
      : super._();
  @override
  OverlayTrack rebuild(void Function(OverlayTrackBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  OverlayTrackBuilder toBuilder() => OverlayTrackBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is OverlayTrack &&
        logoAssetId == other.logoAssetId &&
        logoPosition == other.logoPosition &&
        tailoredForMark == other.tailoredForMark;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, logoAssetId.hashCode);
    _$hash = $jc(_$hash, logoPosition.hashCode);
    _$hash = $jc(_$hash, tailoredForMark.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'OverlayTrack')
          ..add('logoAssetId', logoAssetId)
          ..add('logoPosition', logoPosition)
          ..add('tailoredForMark', tailoredForMark))
        .toString();
  }
}

class OverlayTrackBuilder
    implements Builder<OverlayTrack, OverlayTrackBuilder> {
  _$OverlayTrack? _$v;

  String? _logoAssetId;
  String? get logoAssetId => _$this._logoAssetId;
  set logoAssetId(String? logoAssetId) => _$this._logoAssetId = logoAssetId;

  OverlayTrackLogoPositionEnum? _logoPosition;
  OverlayTrackLogoPositionEnum? get logoPosition => _$this._logoPosition;
  set logoPosition(OverlayTrackLogoPositionEnum? logoPosition) =>
      _$this._logoPosition = logoPosition;

  TailoredForMarkBuilder? _tailoredForMark;
  TailoredForMarkBuilder get tailoredForMark =>
      _$this._tailoredForMark ??= TailoredForMarkBuilder();
  set tailoredForMark(TailoredForMarkBuilder? tailoredForMark) =>
      _$this._tailoredForMark = tailoredForMark;

  OverlayTrackBuilder() {
    OverlayTrack._defaults(this);
  }

  OverlayTrackBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _logoAssetId = $v.logoAssetId;
      _logoPosition = $v.logoPosition;
      _tailoredForMark = $v.tailoredForMark?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(OverlayTrack other) {
    _$v = other as _$OverlayTrack;
  }

  @override
  void update(void Function(OverlayTrackBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  OverlayTrack build() => _build();

  _$OverlayTrack _build() {
    _$OverlayTrack _$result;
    try {
      _$result = _$v ??
          _$OverlayTrack._(
            logoAssetId: logoAssetId,
            logoPosition: logoPosition,
            tailoredForMark: _tailoredForMark?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'tailoredForMark';
        _tailoredForMark?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'OverlayTrack', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
