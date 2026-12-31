// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'crop_keyframe.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CropKeyframe extends CropKeyframe {
  @override
  final int atMs;
  @override
  final num? scale;
  @override
  final num? x;
  @override
  final num? y;

  factory _$CropKeyframe([void Function(CropKeyframeBuilder)? updates]) =>
      (CropKeyframeBuilder()..update(updates))._build();

  _$CropKeyframe._({required this.atMs, this.scale, this.x, this.y})
      : super._();
  @override
  CropKeyframe rebuild(void Function(CropKeyframeBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CropKeyframeBuilder toBuilder() => CropKeyframeBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CropKeyframe &&
        atMs == other.atMs &&
        scale == other.scale &&
        x == other.x &&
        y == other.y;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, atMs.hashCode);
    _$hash = $jc(_$hash, scale.hashCode);
    _$hash = $jc(_$hash, x.hashCode);
    _$hash = $jc(_$hash, y.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'CropKeyframe')
          ..add('atMs', atMs)
          ..add('scale', scale)
          ..add('x', x)
          ..add('y', y))
        .toString();
  }
}

class CropKeyframeBuilder
    implements Builder<CropKeyframe, CropKeyframeBuilder> {
  _$CropKeyframe? _$v;

  int? _atMs;
  int? get atMs => _$this._atMs;
  set atMs(int? atMs) => _$this._atMs = atMs;

  num? _scale;
  num? get scale => _$this._scale;
  set scale(num? scale) => _$this._scale = scale;

  num? _x;
  num? get x => _$this._x;
  set x(num? x) => _$this._x = x;

  num? _y;
  num? get y => _$this._y;
  set y(num? y) => _$this._y = y;

  CropKeyframeBuilder() {
    CropKeyframe._defaults(this);
  }

  CropKeyframeBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _atMs = $v.atMs;
      _scale = $v.scale;
      _x = $v.x;
      _y = $v.y;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CropKeyframe other) {
    _$v = other as _$CropKeyframe;
  }

  @override
  void update(void Function(CropKeyframeBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CropKeyframe build() => _build();

  _$CropKeyframe _build() {
    final _$result = _$v ??
        _$CropKeyframe._(
          atMs: BuiltValueNullFieldError.checkNotNull(
              atMs, r'CropKeyframe', 'atMs'),
          scale: scale,
          x: x,
          y: y,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
