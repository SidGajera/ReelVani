//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'audio_track.g.dart';

/// AudioTrack
///
/// Properties:
/// * [duckingDb] 
/// * [duckingEnabled] 
/// * [eqPreset] 
/// * [musicAssetId] 
/// * [ttsUserConfirmed] 
/// * [voiceCloneDetected] 
/// * [voiceoverAssetId] 
/// * [voiceoverSource] 
@BuiltValue()
abstract class AudioTrack implements Built<AudioTrack, AudioTrackBuilder> {
  @BuiltValueField(wireName: r'ducking_db')
  num? get duckingDb;

  @BuiltValueField(wireName: r'ducking_enabled')
  bool? get duckingEnabled;

  @BuiltValueField(wireName: r'eq_preset')
  AudioTrackEqPresetEnum? get eqPreset;
  // enum eqPresetEnum {  natural,  voice_clarity,  warm,  };

  @BuiltValueField(wireName: r'music_asset_id')
  String? get musicAssetId;

  @BuiltValueField(wireName: r'tts_user_confirmed')
  bool? get ttsUserConfirmed;

  @BuiltValueField(wireName: r'voice_clone_detected')
  bool? get voiceCloneDetected;

  @BuiltValueField(wireName: r'voiceover_asset_id')
  String? get voiceoverAssetId;

  @BuiltValueField(wireName: r'voiceover_source')
  AudioTrackVoiceoverSourceEnum? get voiceoverSource;
  // enum voiceoverSourceEnum {  none,  recorded,  tts,  };

  AudioTrack._();

  factory AudioTrack([void updates(AudioTrackBuilder b)]) = _$AudioTrack;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AudioTrackBuilder b) => b
      ..duckingDb = -12.0
      ..duckingEnabled = true
      ..eqPreset = AudioTrackEqPresetEnum.valueOf('voice_clarity')
      ..ttsUserConfirmed = false
      ..voiceCloneDetected = false
      ..voiceoverSource = AudioTrackVoiceoverSourceEnum.valueOf('none');

  @BuiltValueSerializer(custom: true)
  static Serializer<AudioTrack> get serializer => _$AudioTrackSerializer();
}

class _$AudioTrackSerializer implements PrimitiveSerializer<AudioTrack> {
  @override
  final Iterable<Type> types = const [AudioTrack, _$AudioTrack];

  @override
  final String wireName = r'AudioTrack';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AudioTrack object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.duckingDb != null) {
      yield r'ducking_db';
      yield serializers.serialize(
        object.duckingDb,
        specifiedType: const FullType(num),
      );
    }
    if (object.duckingEnabled != null) {
      yield r'ducking_enabled';
      yield serializers.serialize(
        object.duckingEnabled,
        specifiedType: const FullType(bool),
      );
    }
    if (object.eqPreset != null) {
      yield r'eq_preset';
      yield serializers.serialize(
        object.eqPreset,
        specifiedType: const FullType(AudioTrackEqPresetEnum),
      );
    }
    if (object.musicAssetId != null) {
      yield r'music_asset_id';
      yield serializers.serialize(
        object.musicAssetId,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.ttsUserConfirmed != null) {
      yield r'tts_user_confirmed';
      yield serializers.serialize(
        object.ttsUserConfirmed,
        specifiedType: const FullType(bool),
      );
    }
    if (object.voiceCloneDetected != null) {
      yield r'voice_clone_detected';
      yield serializers.serialize(
        object.voiceCloneDetected,
        specifiedType: const FullType(bool),
      );
    }
    if (object.voiceoverAssetId != null) {
      yield r'voiceover_asset_id';
      yield serializers.serialize(
        object.voiceoverAssetId,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.voiceoverSource != null) {
      yield r'voiceover_source';
      yield serializers.serialize(
        object.voiceoverSource,
        specifiedType: const FullType(AudioTrackVoiceoverSourceEnum),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    AudioTrack object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AudioTrackBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'ducking_db':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(num),
          ) as num?;
          if (valueDes == null) continue;
          result.duckingDb = valueDes;
          break;
        case r'ducking_enabled':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.duckingEnabled = valueDes;
          break;
        case r'eq_preset':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(AudioTrackEqPresetEnum),
          ) as AudioTrackEqPresetEnum?;
          if (valueDes == null) continue;
          result.eqPreset = valueDes;
          break;
        case r'music_asset_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.musicAssetId = valueDes;
          break;
        case r'tts_user_confirmed':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.ttsUserConfirmed = valueDes;
          break;
        case r'voice_clone_detected':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.voiceCloneDetected = valueDes;
          break;
        case r'voiceover_asset_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.voiceoverAssetId = valueDes;
          break;
        case r'voiceover_source':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(AudioTrackVoiceoverSourceEnum),
          ) as AudioTrackVoiceoverSourceEnum?;
          if (valueDes == null) continue;
          result.voiceoverSource = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AudioTrack deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AudioTrackBuilder();
    final serializedList = (serialized as Iterable<Object?>).toList();
    final unhandled = <Object?>[];
    _deserializeProperties(
      serializers,
      serialized,
      specifiedType: specifiedType,
      serializedList: serializedList,
      unhandled: unhandled,
      result: result,
    );
    return result.build();
  }
}


class AudioTrackEqPresetEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'natural')
  static const AudioTrackEqPresetEnum natural = _$audioTrackEqPresetEnum_natural;
  @BuiltValueEnumConst(wireName: r'voice_clarity')
  static const AudioTrackEqPresetEnum voiceClarity = _$audioTrackEqPresetEnum_voiceClarity;
  @BuiltValueEnumConst(wireName: r'warm')
  static const AudioTrackEqPresetEnum warm = _$audioTrackEqPresetEnum_warm;

  static Serializer<AudioTrackEqPresetEnum> get serializer => _$audioTrackEqPresetEnumSerializer;

  const AudioTrackEqPresetEnum._(String name): super(name);

  static BuiltSet<AudioTrackEqPresetEnum> get values => _$audioTrackEqPresetEnumValues;
  static AudioTrackEqPresetEnum valueOf(String name) => _$audioTrackEqPresetEnumValueOf(name);
}

class AudioTrackVoiceoverSourceEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'none')
  static const AudioTrackVoiceoverSourceEnum none = _$audioTrackVoiceoverSourceEnum_none;
  @BuiltValueEnumConst(wireName: r'recorded')
  static const AudioTrackVoiceoverSourceEnum recorded = _$audioTrackVoiceoverSourceEnum_recorded;
  @BuiltValueEnumConst(wireName: r'tts')
  static const AudioTrackVoiceoverSourceEnum tts = _$audioTrackVoiceoverSourceEnum_tts;

  static Serializer<AudioTrackVoiceoverSourceEnum> get serializer => _$audioTrackVoiceoverSourceEnumSerializer;

  const AudioTrackVoiceoverSourceEnum._(String name): super(name);

  static BuiltSet<AudioTrackVoiceoverSourceEnum> get values => _$audioTrackVoiceoverSourceEnumValues;
  static AudioTrackVoiceoverSourceEnum valueOf(String name) => _$audioTrackVoiceoverSourceEnumValueOf(name);
}

