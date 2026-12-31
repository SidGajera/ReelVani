// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'edl_document.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const EdlDocumentSchemaVersionEnum _$edlDocumentSchemaVersionEnum_n1period0 =
    const EdlDocumentSchemaVersionEnum._('n1period0');

EdlDocumentSchemaVersionEnum _$edlDocumentSchemaVersionEnumValueOf(
    String name) {
  switch (name) {
    case 'n1period0':
      return _$edlDocumentSchemaVersionEnum_n1period0;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<EdlDocumentSchemaVersionEnum>
    _$edlDocumentSchemaVersionEnumValues =
    BuiltSet<EdlDocumentSchemaVersionEnum>(const <EdlDocumentSchemaVersionEnum>[
  _$edlDocumentSchemaVersionEnum_n1period0,
]);

Serializer<EdlDocumentSchemaVersionEnum>
    _$edlDocumentSchemaVersionEnumSerializer =
    _$EdlDocumentSchemaVersionEnumSerializer();

class _$EdlDocumentSchemaVersionEnumSerializer
    implements PrimitiveSerializer<EdlDocumentSchemaVersionEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'n1period0': '1.0',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    '1.0': 'n1period0',
  };

  @override
  final Iterable<Type> types = const <Type>[EdlDocumentSchemaVersionEnum];
  @override
  final String wireName = 'EdlDocumentSchemaVersionEnum';

  @override
  Object serialize(Serializers serializers, EdlDocumentSchemaVersionEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  EdlDocumentSchemaVersionEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      EdlDocumentSchemaVersionEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$EdlDocument extends EdlDocument {
  @override
  final AudioTrack? audio;
  @override
  final CaptionTrack? captions;
  @override
  final OutputSettings? output;
  @override
  final OverlayTrack? overlays;
  @override
  final EdlDocumentSchemaVersionEnum? schemaVersion;
  @override
  final BuiltList<VideoClipItem>? videoClips;

  factory _$EdlDocument([void Function(EdlDocumentBuilder)? updates]) =>
      (EdlDocumentBuilder()..update(updates))._build();

  _$EdlDocument._(
      {this.audio,
      this.captions,
      this.output,
      this.overlays,
      this.schemaVersion,
      this.videoClips})
      : super._();
  @override
  EdlDocument rebuild(void Function(EdlDocumentBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  EdlDocumentBuilder toBuilder() => EdlDocumentBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is EdlDocument &&
        audio == other.audio &&
        captions == other.captions &&
        output == other.output &&
        overlays == other.overlays &&
        schemaVersion == other.schemaVersion &&
        videoClips == other.videoClips;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, audio.hashCode);
    _$hash = $jc(_$hash, captions.hashCode);
    _$hash = $jc(_$hash, output.hashCode);
    _$hash = $jc(_$hash, overlays.hashCode);
    _$hash = $jc(_$hash, schemaVersion.hashCode);
    _$hash = $jc(_$hash, videoClips.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'EdlDocument')
          ..add('audio', audio)
          ..add('captions', captions)
          ..add('output', output)
          ..add('overlays', overlays)
          ..add('schemaVersion', schemaVersion)
          ..add('videoClips', videoClips))
        .toString();
  }
}

class EdlDocumentBuilder implements Builder<EdlDocument, EdlDocumentBuilder> {
  _$EdlDocument? _$v;

  AudioTrackBuilder? _audio;
  AudioTrackBuilder get audio => _$this._audio ??= AudioTrackBuilder();
  set audio(AudioTrackBuilder? audio) => _$this._audio = audio;

  CaptionTrackBuilder? _captions;
  CaptionTrackBuilder get captions =>
      _$this._captions ??= CaptionTrackBuilder();
  set captions(CaptionTrackBuilder? captions) => _$this._captions = captions;

  OutputSettingsBuilder? _output;
  OutputSettingsBuilder get output =>
      _$this._output ??= OutputSettingsBuilder();
  set output(OutputSettingsBuilder? output) => _$this._output = output;

  OverlayTrackBuilder? _overlays;
  OverlayTrackBuilder get overlays =>
      _$this._overlays ??= OverlayTrackBuilder();
  set overlays(OverlayTrackBuilder? overlays) => _$this._overlays = overlays;

  EdlDocumentSchemaVersionEnum? _schemaVersion;
  EdlDocumentSchemaVersionEnum? get schemaVersion => _$this._schemaVersion;
  set schemaVersion(EdlDocumentSchemaVersionEnum? schemaVersion) =>
      _$this._schemaVersion = schemaVersion;

  ListBuilder<VideoClipItem>? _videoClips;
  ListBuilder<VideoClipItem> get videoClips =>
      _$this._videoClips ??= ListBuilder<VideoClipItem>();
  set videoClips(ListBuilder<VideoClipItem>? videoClips) =>
      _$this._videoClips = videoClips;

  EdlDocumentBuilder() {
    EdlDocument._defaults(this);
  }

  EdlDocumentBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _audio = $v.audio?.toBuilder();
      _captions = $v.captions?.toBuilder();
      _output = $v.output?.toBuilder();
      _overlays = $v.overlays?.toBuilder();
      _schemaVersion = $v.schemaVersion;
      _videoClips = $v.videoClips?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(EdlDocument other) {
    _$v = other as _$EdlDocument;
  }

  @override
  void update(void Function(EdlDocumentBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  EdlDocument build() => _build();

  _$EdlDocument _build() {
    _$EdlDocument _$result;
    try {
      _$result = _$v ??
          _$EdlDocument._(
            audio: _audio?.build(),
            captions: _captions?.build(),
            output: _output?.build(),
            overlays: _overlays?.build(),
            schemaVersion: schemaVersion,
            videoClips: _videoClips?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'audio';
        _audio?.build();
        _$failedField = 'captions';
        _captions?.build();
        _$failedField = 'output';
        _output?.build();
        _$failedField = 'overlays';
        _overlays?.build();

        _$failedField = 'videoClips';
        _videoClips?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'EdlDocument', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
