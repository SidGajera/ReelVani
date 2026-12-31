// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'video_clip_item.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const VideoClipItemSourceOriginEnum _$videoClipItemSourceOriginEnum_recorded =
    const VideoClipItemSourceOriginEnum._('recorded');
const VideoClipItemSourceOriginEnum _$videoClipItemSourceOriginEnum_imported =
    const VideoClipItemSourceOriginEnum._('imported');
const VideoClipItemSourceOriginEnum
    _$videoClipItemSourceOriginEnum_aiGenerated =
    const VideoClipItemSourceOriginEnum._('aiGenerated');

VideoClipItemSourceOriginEnum _$videoClipItemSourceOriginEnumValueOf(
    String name) {
  switch (name) {
    case 'recorded':
      return _$videoClipItemSourceOriginEnum_recorded;
    case 'imported':
      return _$videoClipItemSourceOriginEnum_imported;
    case 'aiGenerated':
      return _$videoClipItemSourceOriginEnum_aiGenerated;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<VideoClipItemSourceOriginEnum>
    _$videoClipItemSourceOriginEnumValues = BuiltSet<
        VideoClipItemSourceOriginEnum>(const <VideoClipItemSourceOriginEnum>[
  _$videoClipItemSourceOriginEnum_recorded,
  _$videoClipItemSourceOriginEnum_imported,
  _$videoClipItemSourceOriginEnum_aiGenerated,
]);

Serializer<VideoClipItemSourceOriginEnum>
    _$videoClipItemSourceOriginEnumSerializer =
    _$VideoClipItemSourceOriginEnumSerializer();

class _$VideoClipItemSourceOriginEnumSerializer
    implements PrimitiveSerializer<VideoClipItemSourceOriginEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'recorded': 'recorded',
    'imported': 'imported',
    'aiGenerated': 'ai_generated',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'recorded': 'recorded',
    'imported': 'imported',
    'ai_generated': 'aiGenerated',
  };

  @override
  final Iterable<Type> types = const <Type>[VideoClipItemSourceOriginEnum];
  @override
  final String wireName = 'VideoClipItemSourceOriginEnum';

  @override
  Object serialize(
          Serializers serializers, VideoClipItemSourceOriginEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  VideoClipItemSourceOriginEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      VideoClipItemSourceOriginEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$VideoClipItem extends VideoClipItem {
  @override
  final bool? aiGenerated;
  @override
  final BuiltList<CropKeyframe>? cropKeyframes;
  @override
  final String id;
  @override
  final int inMs;
  @override
  final int outMs;
  @override
  final String sourceAssetId;
  @override
  final VideoClipItemSourceOriginEnum? sourceOrigin;
  @override
  final num? speed;

  factory _$VideoClipItem([void Function(VideoClipItemBuilder)? updates]) =>
      (VideoClipItemBuilder()..update(updates))._build();

  _$VideoClipItem._(
      {this.aiGenerated,
      this.cropKeyframes,
      required this.id,
      required this.inMs,
      required this.outMs,
      required this.sourceAssetId,
      this.sourceOrigin,
      this.speed})
      : super._();
  @override
  VideoClipItem rebuild(void Function(VideoClipItemBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  VideoClipItemBuilder toBuilder() => VideoClipItemBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is VideoClipItem &&
        aiGenerated == other.aiGenerated &&
        cropKeyframes == other.cropKeyframes &&
        id == other.id &&
        inMs == other.inMs &&
        outMs == other.outMs &&
        sourceAssetId == other.sourceAssetId &&
        sourceOrigin == other.sourceOrigin &&
        speed == other.speed;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, aiGenerated.hashCode);
    _$hash = $jc(_$hash, cropKeyframes.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, inMs.hashCode);
    _$hash = $jc(_$hash, outMs.hashCode);
    _$hash = $jc(_$hash, sourceAssetId.hashCode);
    _$hash = $jc(_$hash, sourceOrigin.hashCode);
    _$hash = $jc(_$hash, speed.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'VideoClipItem')
          ..add('aiGenerated', aiGenerated)
          ..add('cropKeyframes', cropKeyframes)
          ..add('id', id)
          ..add('inMs', inMs)
          ..add('outMs', outMs)
          ..add('sourceAssetId', sourceAssetId)
          ..add('sourceOrigin', sourceOrigin)
          ..add('speed', speed))
        .toString();
  }
}

class VideoClipItemBuilder
    implements Builder<VideoClipItem, VideoClipItemBuilder> {
  _$VideoClipItem? _$v;

  bool? _aiGenerated;
  bool? get aiGenerated => _$this._aiGenerated;
  set aiGenerated(bool? aiGenerated) => _$this._aiGenerated = aiGenerated;

  ListBuilder<CropKeyframe>? _cropKeyframes;
  ListBuilder<CropKeyframe> get cropKeyframes =>
      _$this._cropKeyframes ??= ListBuilder<CropKeyframe>();
  set cropKeyframes(ListBuilder<CropKeyframe>? cropKeyframes) =>
      _$this._cropKeyframes = cropKeyframes;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  int? _inMs;
  int? get inMs => _$this._inMs;
  set inMs(int? inMs) => _$this._inMs = inMs;

  int? _outMs;
  int? get outMs => _$this._outMs;
  set outMs(int? outMs) => _$this._outMs = outMs;

  String? _sourceAssetId;
  String? get sourceAssetId => _$this._sourceAssetId;
  set sourceAssetId(String? sourceAssetId) =>
      _$this._sourceAssetId = sourceAssetId;

  VideoClipItemSourceOriginEnum? _sourceOrigin;
  VideoClipItemSourceOriginEnum? get sourceOrigin => _$this._sourceOrigin;
  set sourceOrigin(VideoClipItemSourceOriginEnum? sourceOrigin) =>
      _$this._sourceOrigin = sourceOrigin;

  num? _speed;
  num? get speed => _$this._speed;
  set speed(num? speed) => _$this._speed = speed;

  VideoClipItemBuilder() {
    VideoClipItem._defaults(this);
  }

  VideoClipItemBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _aiGenerated = $v.aiGenerated;
      _cropKeyframes = $v.cropKeyframes?.toBuilder();
      _id = $v.id;
      _inMs = $v.inMs;
      _outMs = $v.outMs;
      _sourceAssetId = $v.sourceAssetId;
      _sourceOrigin = $v.sourceOrigin;
      _speed = $v.speed;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(VideoClipItem other) {
    _$v = other as _$VideoClipItem;
  }

  @override
  void update(void Function(VideoClipItemBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  VideoClipItem build() => _build();

  _$VideoClipItem _build() {
    _$VideoClipItem _$result;
    try {
      _$result = _$v ??
          _$VideoClipItem._(
            aiGenerated: aiGenerated,
            cropKeyframes: _cropKeyframes?.build(),
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'VideoClipItem', 'id'),
            inMs: BuiltValueNullFieldError.checkNotNull(
                inMs, r'VideoClipItem', 'inMs'),
            outMs: BuiltValueNullFieldError.checkNotNull(
                outMs, r'VideoClipItem', 'outMs'),
            sourceAssetId: BuiltValueNullFieldError.checkNotNull(
                sourceAssetId, r'VideoClipItem', 'sourceAssetId'),
            sourceOrigin: sourceOrigin,
            speed: speed,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'cropKeyframes';
        _cropKeyframes?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'VideoClipItem', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
