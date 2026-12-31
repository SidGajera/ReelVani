// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'upload_create_body.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const UploadCreateBodyKindEnum _$uploadCreateBodyKindEnum_sourceVideo =
    const UploadCreateBodyKindEnum._('sourceVideo');
const UploadCreateBodyKindEnum _$uploadCreateBodyKindEnum_sourceImage =
    const UploadCreateBodyKindEnum._('sourceImage');
const UploadCreateBodyKindEnum _$uploadCreateBodyKindEnum_logo =
    const UploadCreateBodyKindEnum._('logo');
const UploadCreateBodyKindEnum _$uploadCreateBodyKindEnum_audio =
    const UploadCreateBodyKindEnum._('audio');
const UploadCreateBodyKindEnum _$uploadCreateBodyKindEnum_thumbnail =
    const UploadCreateBodyKindEnum._('thumbnail');
const UploadCreateBodyKindEnum _$uploadCreateBodyKindEnum_export_ =
    const UploadCreateBodyKindEnum._('export_');

UploadCreateBodyKindEnum _$uploadCreateBodyKindEnumValueOf(String name) {
  switch (name) {
    case 'sourceVideo':
      return _$uploadCreateBodyKindEnum_sourceVideo;
    case 'sourceImage':
      return _$uploadCreateBodyKindEnum_sourceImage;
    case 'logo':
      return _$uploadCreateBodyKindEnum_logo;
    case 'audio':
      return _$uploadCreateBodyKindEnum_audio;
    case 'thumbnail':
      return _$uploadCreateBodyKindEnum_thumbnail;
    case 'export_':
      return _$uploadCreateBodyKindEnum_export_;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<UploadCreateBodyKindEnum> _$uploadCreateBodyKindEnumValues =
    BuiltSet<UploadCreateBodyKindEnum>(const <UploadCreateBodyKindEnum>[
  _$uploadCreateBodyKindEnum_sourceVideo,
  _$uploadCreateBodyKindEnum_sourceImage,
  _$uploadCreateBodyKindEnum_logo,
  _$uploadCreateBodyKindEnum_audio,
  _$uploadCreateBodyKindEnum_thumbnail,
  _$uploadCreateBodyKindEnum_export_,
]);

Serializer<UploadCreateBodyKindEnum> _$uploadCreateBodyKindEnumSerializer =
    _$UploadCreateBodyKindEnumSerializer();

class _$UploadCreateBodyKindEnumSerializer
    implements PrimitiveSerializer<UploadCreateBodyKindEnum> {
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
  final Iterable<Type> types = const <Type>[UploadCreateBodyKindEnum];
  @override
  final String wireName = 'UploadCreateBodyKindEnum';

  @override
  Object serialize(Serializers serializers, UploadCreateBodyKindEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  UploadCreateBodyKindEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      UploadCreateBodyKindEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$UploadCreateBody extends UploadCreateBody {
  @override
  final int bytes;
  @override
  final int? durationMs;
  @override
  final UploadCreateBodyKindEnum kind;
  @override
  final String mime;
  @override
  final int? partSizeBytes;
  @override
  final String? sha256;

  factory _$UploadCreateBody(
          [void Function(UploadCreateBodyBuilder)? updates]) =>
      (UploadCreateBodyBuilder()..update(updates))._build();

  _$UploadCreateBody._(
      {required this.bytes,
      this.durationMs,
      required this.kind,
      required this.mime,
      this.partSizeBytes,
      this.sha256})
      : super._();
  @override
  UploadCreateBody rebuild(void Function(UploadCreateBodyBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  UploadCreateBodyBuilder toBuilder() =>
      UploadCreateBodyBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is UploadCreateBody &&
        bytes == other.bytes &&
        durationMs == other.durationMs &&
        kind == other.kind &&
        mime == other.mime &&
        partSizeBytes == other.partSizeBytes &&
        sha256 == other.sha256;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, bytes.hashCode);
    _$hash = $jc(_$hash, durationMs.hashCode);
    _$hash = $jc(_$hash, kind.hashCode);
    _$hash = $jc(_$hash, mime.hashCode);
    _$hash = $jc(_$hash, partSizeBytes.hashCode);
    _$hash = $jc(_$hash, sha256.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'UploadCreateBody')
          ..add('bytes', bytes)
          ..add('durationMs', durationMs)
          ..add('kind', kind)
          ..add('mime', mime)
          ..add('partSizeBytes', partSizeBytes)
          ..add('sha256', sha256))
        .toString();
  }
}

class UploadCreateBodyBuilder
    implements Builder<UploadCreateBody, UploadCreateBodyBuilder> {
  _$UploadCreateBody? _$v;

  int? _bytes;
  int? get bytes => _$this._bytes;
  set bytes(int? bytes) => _$this._bytes = bytes;

  int? _durationMs;
  int? get durationMs => _$this._durationMs;
  set durationMs(int? durationMs) => _$this._durationMs = durationMs;

  UploadCreateBodyKindEnum? _kind;
  UploadCreateBodyKindEnum? get kind => _$this._kind;
  set kind(UploadCreateBodyKindEnum? kind) => _$this._kind = kind;

  String? _mime;
  String? get mime => _$this._mime;
  set mime(String? mime) => _$this._mime = mime;

  int? _partSizeBytes;
  int? get partSizeBytes => _$this._partSizeBytes;
  set partSizeBytes(int? partSizeBytes) =>
      _$this._partSizeBytes = partSizeBytes;

  String? _sha256;
  String? get sha256 => _$this._sha256;
  set sha256(String? sha256) => _$this._sha256 = sha256;

  UploadCreateBodyBuilder() {
    UploadCreateBody._defaults(this);
  }

  UploadCreateBodyBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _bytes = $v.bytes;
      _durationMs = $v.durationMs;
      _kind = $v.kind;
      _mime = $v.mime;
      _partSizeBytes = $v.partSizeBytes;
      _sha256 = $v.sha256;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(UploadCreateBody other) {
    _$v = other as _$UploadCreateBody;
  }

  @override
  void update(void Function(UploadCreateBodyBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  UploadCreateBody build() => _build();

  _$UploadCreateBody _build() {
    final _$result = _$v ??
        _$UploadCreateBody._(
          bytes: BuiltValueNullFieldError.checkNotNull(
              bytes, r'UploadCreateBody', 'bytes'),
          durationMs: durationMs,
          kind: BuiltValueNullFieldError.checkNotNull(
              kind, r'UploadCreateBody', 'kind'),
          mime: BuiltValueNullFieldError.checkNotNull(
              mime, r'UploadCreateBody', 'mime'),
          partSizeBytes: partSizeBytes,
          sha256: sha256,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
