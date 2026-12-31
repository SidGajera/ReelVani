// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'audio_track.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AudioTrackEqPresetEnum _$audioTrackEqPresetEnum_natural =
    const AudioTrackEqPresetEnum._('natural');
const AudioTrackEqPresetEnum _$audioTrackEqPresetEnum_voiceClarity =
    const AudioTrackEqPresetEnum._('voiceClarity');
const AudioTrackEqPresetEnum _$audioTrackEqPresetEnum_warm =
    const AudioTrackEqPresetEnum._('warm');

AudioTrackEqPresetEnum _$audioTrackEqPresetEnumValueOf(String name) {
  switch (name) {
    case 'natural':
      return _$audioTrackEqPresetEnum_natural;
    case 'voiceClarity':
      return _$audioTrackEqPresetEnum_voiceClarity;
    case 'warm':
      return _$audioTrackEqPresetEnum_warm;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AudioTrackEqPresetEnum> _$audioTrackEqPresetEnumValues =
    BuiltSet<AudioTrackEqPresetEnum>(const <AudioTrackEqPresetEnum>[
  _$audioTrackEqPresetEnum_natural,
  _$audioTrackEqPresetEnum_voiceClarity,
  _$audioTrackEqPresetEnum_warm,
]);

const AudioTrackVoiceoverSourceEnum _$audioTrackVoiceoverSourceEnum_none =
    const AudioTrackVoiceoverSourceEnum._('none');
const AudioTrackVoiceoverSourceEnum _$audioTrackVoiceoverSourceEnum_recorded =
    const AudioTrackVoiceoverSourceEnum._('recorded');
const AudioTrackVoiceoverSourceEnum _$audioTrackVoiceoverSourceEnum_tts =
    const AudioTrackVoiceoverSourceEnum._('tts');

AudioTrackVoiceoverSourceEnum _$audioTrackVoiceoverSourceEnumValueOf(
    String name) {
  switch (name) {
    case 'none':
      return _$audioTrackVoiceoverSourceEnum_none;
    case 'recorded':
      return _$audioTrackVoiceoverSourceEnum_recorded;
    case 'tts':
      return _$audioTrackVoiceoverSourceEnum_tts;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AudioTrackVoiceoverSourceEnum>
    _$audioTrackVoiceoverSourceEnumValues = BuiltSet<
        AudioTrackVoiceoverSourceEnum>(const <AudioTrackVoiceoverSourceEnum>[
  _$audioTrackVoiceoverSourceEnum_none,
  _$audioTrackVoiceoverSourceEnum_recorded,
  _$audioTrackVoiceoverSourceEnum_tts,
]);

Serializer<AudioTrackEqPresetEnum> _$audioTrackEqPresetEnumSerializer =
    _$AudioTrackEqPresetEnumSerializer();
Serializer<AudioTrackVoiceoverSourceEnum>
    _$audioTrackVoiceoverSourceEnumSerializer =
    _$AudioTrackVoiceoverSourceEnumSerializer();

class _$AudioTrackEqPresetEnumSerializer
    implements PrimitiveSerializer<AudioTrackEqPresetEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'natural': 'natural',
    'voiceClarity': 'voice_clarity',
    'warm': 'warm',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'natural': 'natural',
    'voice_clarity': 'voiceClarity',
    'warm': 'warm',
  };

  @override
  final Iterable<Type> types = const <Type>[AudioTrackEqPresetEnum];
  @override
  final String wireName = 'AudioTrackEqPresetEnum';

  @override
  Object serialize(Serializers serializers, AudioTrackEqPresetEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AudioTrackEqPresetEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AudioTrackEqPresetEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AudioTrackVoiceoverSourceEnumSerializer
    implements PrimitiveSerializer<AudioTrackVoiceoverSourceEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'none': 'none',
    'recorded': 'recorded',
    'tts': 'tts',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'none': 'none',
    'recorded': 'recorded',
    'tts': 'tts',
  };

  @override
  final Iterable<Type> types = const <Type>[AudioTrackVoiceoverSourceEnum];
  @override
  final String wireName = 'AudioTrackVoiceoverSourceEnum';

  @override
  Object serialize(
          Serializers serializers, AudioTrackVoiceoverSourceEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AudioTrackVoiceoverSourceEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AudioTrackVoiceoverSourceEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AudioTrack extends AudioTrack {
  @override
  final num? duckingDb;
  @override
  final bool? duckingEnabled;
  @override
  final AudioTrackEqPresetEnum? eqPreset;
  @override
  final String? musicAssetId;
  @override
  final bool? ttsUserConfirmed;
  @override
  final bool? voiceCloneDetected;
  @override
  final String? voiceoverAssetId;
  @override
  final AudioTrackVoiceoverSourceEnum? voiceoverSource;

  factory _$AudioTrack([void Function(AudioTrackBuilder)? updates]) =>
      (AudioTrackBuilder()..update(updates))._build();

  _$AudioTrack._(
      {this.duckingDb,
      this.duckingEnabled,
      this.eqPreset,
      this.musicAssetId,
      this.ttsUserConfirmed,
      this.voiceCloneDetected,
      this.voiceoverAssetId,
      this.voiceoverSource})
      : super._();
  @override
  AudioTrack rebuild(void Function(AudioTrackBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AudioTrackBuilder toBuilder() => AudioTrackBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AudioTrack &&
        duckingDb == other.duckingDb &&
        duckingEnabled == other.duckingEnabled &&
        eqPreset == other.eqPreset &&
        musicAssetId == other.musicAssetId &&
        ttsUserConfirmed == other.ttsUserConfirmed &&
        voiceCloneDetected == other.voiceCloneDetected &&
        voiceoverAssetId == other.voiceoverAssetId &&
        voiceoverSource == other.voiceoverSource;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, duckingDb.hashCode);
    _$hash = $jc(_$hash, duckingEnabled.hashCode);
    _$hash = $jc(_$hash, eqPreset.hashCode);
    _$hash = $jc(_$hash, musicAssetId.hashCode);
    _$hash = $jc(_$hash, ttsUserConfirmed.hashCode);
    _$hash = $jc(_$hash, voiceCloneDetected.hashCode);
    _$hash = $jc(_$hash, voiceoverAssetId.hashCode);
    _$hash = $jc(_$hash, voiceoverSource.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AudioTrack')
          ..add('duckingDb', duckingDb)
          ..add('duckingEnabled', duckingEnabled)
          ..add('eqPreset', eqPreset)
          ..add('musicAssetId', musicAssetId)
          ..add('ttsUserConfirmed', ttsUserConfirmed)
          ..add('voiceCloneDetected', voiceCloneDetected)
          ..add('voiceoverAssetId', voiceoverAssetId)
          ..add('voiceoverSource', voiceoverSource))
        .toString();
  }
}

class AudioTrackBuilder implements Builder<AudioTrack, AudioTrackBuilder> {
  _$AudioTrack? _$v;

  num? _duckingDb;
  num? get duckingDb => _$this._duckingDb;
  set duckingDb(num? duckingDb) => _$this._duckingDb = duckingDb;

  bool? _duckingEnabled;
  bool? get duckingEnabled => _$this._duckingEnabled;
  set duckingEnabled(bool? duckingEnabled) =>
      _$this._duckingEnabled = duckingEnabled;

  AudioTrackEqPresetEnum? _eqPreset;
  AudioTrackEqPresetEnum? get eqPreset => _$this._eqPreset;
  set eqPreset(AudioTrackEqPresetEnum? eqPreset) => _$this._eqPreset = eqPreset;

  String? _musicAssetId;
  String? get musicAssetId => _$this._musicAssetId;
  set musicAssetId(String? musicAssetId) => _$this._musicAssetId = musicAssetId;

  bool? _ttsUserConfirmed;
  bool? get ttsUserConfirmed => _$this._ttsUserConfirmed;
  set ttsUserConfirmed(bool? ttsUserConfirmed) =>
      _$this._ttsUserConfirmed = ttsUserConfirmed;

  bool? _voiceCloneDetected;
  bool? get voiceCloneDetected => _$this._voiceCloneDetected;
  set voiceCloneDetected(bool? voiceCloneDetected) =>
      _$this._voiceCloneDetected = voiceCloneDetected;

  String? _voiceoverAssetId;
  String? get voiceoverAssetId => _$this._voiceoverAssetId;
  set voiceoverAssetId(String? voiceoverAssetId) =>
      _$this._voiceoverAssetId = voiceoverAssetId;

  AudioTrackVoiceoverSourceEnum? _voiceoverSource;
  AudioTrackVoiceoverSourceEnum? get voiceoverSource => _$this._voiceoverSource;
  set voiceoverSource(AudioTrackVoiceoverSourceEnum? voiceoverSource) =>
      _$this._voiceoverSource = voiceoverSource;

  AudioTrackBuilder() {
    AudioTrack._defaults(this);
  }

  AudioTrackBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _duckingDb = $v.duckingDb;
      _duckingEnabled = $v.duckingEnabled;
      _eqPreset = $v.eqPreset;
      _musicAssetId = $v.musicAssetId;
      _ttsUserConfirmed = $v.ttsUserConfirmed;
      _voiceCloneDetected = $v.voiceCloneDetected;
      _voiceoverAssetId = $v.voiceoverAssetId;
      _voiceoverSource = $v.voiceoverSource;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AudioTrack other) {
    _$v = other as _$AudioTrack;
  }

  @override
  void update(void Function(AudioTrackBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AudioTrack build() => _build();

  _$AudioTrack _build() {
    final _$result = _$v ??
        _$AudioTrack._(
          duckingDb: duckingDb,
          duckingEnabled: duckingEnabled,
          eqPreset: eqPreset,
          musicAssetId: musicAssetId,
          ttsUserConfirmed: ttsUserConfirmed,
          voiceCloneDetected: voiceCloneDetected,
          voiceoverAssetId: voiceoverAssetId,
          voiceoverSource: voiceoverSource,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
