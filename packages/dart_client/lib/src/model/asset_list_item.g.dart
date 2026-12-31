// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'asset_list_item.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AssetListItemKindEnum _$assetListItemKindEnum_sourceVideo =
    const AssetListItemKindEnum._('sourceVideo');
const AssetListItemKindEnum _$assetListItemKindEnum_sourceImage =
    const AssetListItemKindEnum._('sourceImage');
const AssetListItemKindEnum _$assetListItemKindEnum_logo =
    const AssetListItemKindEnum._('logo');
const AssetListItemKindEnum _$assetListItemKindEnum_audio =
    const AssetListItemKindEnum._('audio');
const AssetListItemKindEnum _$assetListItemKindEnum_thumbnail =
    const AssetListItemKindEnum._('thumbnail');
const AssetListItemKindEnum _$assetListItemKindEnum_export_ =
    const AssetListItemKindEnum._('export_');

AssetListItemKindEnum _$assetListItemKindEnumValueOf(String name) {
  switch (name) {
    case 'sourceVideo':
      return _$assetListItemKindEnum_sourceVideo;
    case 'sourceImage':
      return _$assetListItemKindEnum_sourceImage;
    case 'logo':
      return _$assetListItemKindEnum_logo;
    case 'audio':
      return _$assetListItemKindEnum_audio;
    case 'thumbnail':
      return _$assetListItemKindEnum_thumbnail;
    case 'export_':
      return _$assetListItemKindEnum_export_;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AssetListItemKindEnum> _$assetListItemKindEnumValues =
    BuiltSet<AssetListItemKindEnum>(const <AssetListItemKindEnum>[
  _$assetListItemKindEnum_sourceVideo,
  _$assetListItemKindEnum_sourceImage,
  _$assetListItemKindEnum_logo,
  _$assetListItemKindEnum_audio,
  _$assetListItemKindEnum_thumbnail,
  _$assetListItemKindEnum_export_,
]);

const AssetListItemStatusEnum _$assetListItemStatusEnum_uploading =
    const AssetListItemStatusEnum._('uploading');
const AssetListItemStatusEnum _$assetListItemStatusEnum_ready =
    const AssetListItemStatusEnum._('ready');
const AssetListItemStatusEnum _$assetListItemStatusEnum_rejected =
    const AssetListItemStatusEnum._('rejected');

AssetListItemStatusEnum _$assetListItemStatusEnumValueOf(String name) {
  switch (name) {
    case 'uploading':
      return _$assetListItemStatusEnum_uploading;
    case 'ready':
      return _$assetListItemStatusEnum_ready;
    case 'rejected':
      return _$assetListItemStatusEnum_rejected;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AssetListItemStatusEnum> _$assetListItemStatusEnumValues =
    BuiltSet<AssetListItemStatusEnum>(const <AssetListItemStatusEnum>[
  _$assetListItemStatusEnum_uploading,
  _$assetListItemStatusEnum_ready,
  _$assetListItemStatusEnum_rejected,
]);

Serializer<AssetListItemKindEnum> _$assetListItemKindEnumSerializer =
    _$AssetListItemKindEnumSerializer();
Serializer<AssetListItemStatusEnum> _$assetListItemStatusEnumSerializer =
    _$AssetListItemStatusEnumSerializer();

class _$AssetListItemKindEnumSerializer
    implements PrimitiveSerializer<AssetListItemKindEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'sourceVideo': 'source_video',
    'sourceImage': 'source_image',
    'logo': 'logo',
    'audio': 'audio',
    'thumbnail': 'thumbnail',
    'export_': 'export',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'source_video': 'sourceVideo',
    'source_image': 'sourceImage',
    'logo': 'logo',
    'audio': 'audio',
    'thumbnail': 'thumbnail',
    'export': 'export_',
  };

  @override
  final Iterable<Type> types = const <Type>[AssetListItemKindEnum];
  @override
  final String wireName = 'AssetListItemKindEnum';

  @override
  Object serialize(Serializers serializers, AssetListItemKindEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AssetListItemKindEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AssetListItemKindEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AssetListItemStatusEnumSerializer
    implements PrimitiveSerializer<AssetListItemStatusEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'uploading': 'uploading',
    'ready': 'ready',
    'rejected': 'rejected',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'uploading': 'uploading',
    'ready': 'ready',
    'rejected': 'rejected',
  };

  @override
  final Iterable<Type> types = const <Type>[AssetListItemStatusEnum];
  @override
  final String wireName = 'AssetListItemStatusEnum';

  @override
  Object serialize(Serializers serializers, AssetListItemStatusEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AssetListItemStatusEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AssetListItemStatusEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AssetListItem extends AssetListItem {
  @override
  final String? blurPlaceholder;
  @override
  final int bytes;
  @override
  final DateTime? createdAt;
  @override
  final int? durationMs;
  @override
  final int? height;
  @override
  final String id;
  @override
  final AssetListItemKindEnum kind;
  @override
  final String mime;
  @override
  final AssetListItemStatusEnum status;
  @override
  final int? thumbnail320Bytes;
  @override
  final String? thumbnail320Url;
  @override
  final int? width;

  factory _$AssetListItem([void Function(AssetListItemBuilder)? updates]) =>
      (AssetListItemBuilder()..update(updates))._build();

  _$AssetListItem._(
      {this.blurPlaceholder,
      required this.bytes,
      this.createdAt,
      this.durationMs,
      this.height,
      required this.id,
      required this.kind,
      required this.mime,
      required this.status,
      this.thumbnail320Bytes,
      this.thumbnail320Url,
      this.width})
      : super._();
  @override
  AssetListItem rebuild(void Function(AssetListItemBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AssetListItemBuilder toBuilder() => AssetListItemBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AssetListItem &&
        blurPlaceholder == other.blurPlaceholder &&
        bytes == other.bytes &&
        createdAt == other.createdAt &&
        durationMs == other.durationMs &&
        height == other.height &&
        id == other.id &&
        kind == other.kind &&
        mime == other.mime &&
        status == other.status &&
        thumbnail320Bytes == other.thumbnail320Bytes &&
        thumbnail320Url == other.thumbnail320Url &&
        width == other.width;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, blurPlaceholder.hashCode);
    _$hash = $jc(_$hash, bytes.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, durationMs.hashCode);
    _$hash = $jc(_$hash, height.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, kind.hashCode);
    _$hash = $jc(_$hash, mime.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, thumbnail320Bytes.hashCode);
    _$hash = $jc(_$hash, thumbnail320Url.hashCode);
    _$hash = $jc(_$hash, width.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AssetListItem')
          ..add('blurPlaceholder', blurPlaceholder)
          ..add('bytes', bytes)
          ..add('createdAt', createdAt)
          ..add('durationMs', durationMs)
          ..add('height', height)
          ..add('id', id)
          ..add('kind', kind)
          ..add('mime', mime)
          ..add('status', status)
          ..add('thumbnail320Bytes', thumbnail320Bytes)
          ..add('thumbnail320Url', thumbnail320Url)
          ..add('width', width))
        .toString();
  }
}

class AssetListItemBuilder
    implements Builder<AssetListItem, AssetListItemBuilder> {
  _$AssetListItem? _$v;

  String? _blurPlaceholder;
  String? get blurPlaceholder => _$this._blurPlaceholder;
  set blurPlaceholder(String? blurPlaceholder) =>
      _$this._blurPlaceholder = blurPlaceholder;

  int? _bytes;
  int? get bytes => _$this._bytes;
  set bytes(int? bytes) => _$this._bytes = bytes;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  int? _durationMs;
  int? get durationMs => _$this._durationMs;
  set durationMs(int? durationMs) => _$this._durationMs = durationMs;

  int? _height;
  int? get height => _$this._height;
  set height(int? height) => _$this._height = height;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  AssetListItemKindEnum? _kind;
  AssetListItemKindEnum? get kind => _$this._kind;
  set kind(AssetListItemKindEnum? kind) => _$this._kind = kind;

  String? _mime;
  String? get mime => _$this._mime;
  set mime(String? mime) => _$this._mime = mime;

  AssetListItemStatusEnum? _status;
  AssetListItemStatusEnum? get status => _$this._status;
  set status(AssetListItemStatusEnum? status) => _$this._status = status;

  int? _thumbnail320Bytes;
  int? get thumbnail320Bytes => _$this._thumbnail320Bytes;
  set thumbnail320Bytes(int? thumbnail320Bytes) =>
      _$this._thumbnail320Bytes = thumbnail320Bytes;

  String? _thumbnail320Url;
  String? get thumbnail320Url => _$this._thumbnail320Url;
  set thumbnail320Url(String? thumbnail320Url) =>
      _$this._thumbnail320Url = thumbnail320Url;

  int? _width;
  int? get width => _$this._width;
  set width(int? width) => _$this._width = width;

  AssetListItemBuilder() {
    AssetListItem._defaults(this);
  }

  AssetListItemBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _blurPlaceholder = $v.blurPlaceholder;
      _bytes = $v.bytes;
      _createdAt = $v.createdAt;
      _durationMs = $v.durationMs;
      _height = $v.height;
      _id = $v.id;
      _kind = $v.kind;
      _mime = $v.mime;
      _status = $v.status;
      _thumbnail320Bytes = $v.thumbnail320Bytes;
      _thumbnail320Url = $v.thumbnail320Url;
      _width = $v.width;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AssetListItem other) {
    _$v = other as _$AssetListItem;
  }

  @override
  void update(void Function(AssetListItemBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AssetListItem build() => _build();

  _$AssetListItem _build() {
    final _$result = _$v ??
        _$AssetListItem._(
          blurPlaceholder: blurPlaceholder,
          bytes: BuiltValueNullFieldError.checkNotNull(
              bytes, r'AssetListItem', 'bytes'),
          createdAt: createdAt,
          durationMs: durationMs,
          height: height,
          id: BuiltValueNullFieldError.checkNotNull(id, r'AssetListItem', 'id'),
          kind: BuiltValueNullFieldError.checkNotNull(
              kind, r'AssetListItem', 'kind'),
          mime: BuiltValueNullFieldError.checkNotNull(
              mime, r'AssetListItem', 'mime'),
          status: BuiltValueNullFieldError.checkNotNull(
              status, r'AssetListItem', 'status'),
          thumbnail320Bytes: thumbnail320Bytes,
          thumbnail320Url: thumbnail320Url,
          width: width,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
