//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:reelvani_api/src/model/caption_track.dart';
import 'package:reelvani_api/src/model/output_settings.dart';
import 'package:reelvani_api/src/model/audio_track.dart';
import 'package:built_collection/built_collection.dart';
import 'package:reelvani_api/src/model/overlay_track.dart';
import 'package:reelvani_api/src/model/video_clip_item.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'edl_document.g.dart';

/// EdlDocument
///
/// Properties:
/// * [audio] 
/// * [captions] 
/// * [output] 
/// * [overlays] 
/// * [schemaVersion] 
/// * [videoClips] 
@BuiltValue()
abstract class EdlDocument implements Built<EdlDocument, EdlDocumentBuilder> {
  @BuiltValueField(wireName: r'audio')
  AudioTrack? get audio;

  @BuiltValueField(wireName: r'captions')
  CaptionTrack? get captions;

  @BuiltValueField(wireName: r'output')
  OutputSettings? get output;

  @BuiltValueField(wireName: r'overlays')
  OverlayTrack? get overlays;

  @BuiltValueField(wireName: r'schema_version')
  EdlDocumentSchemaVersionEnum? get schemaVersion;
  // enum schemaVersionEnum {  1.0,  };

  @BuiltValueField(wireName: r'video_clips')
  BuiltList<VideoClipItem>? get videoClips;

  EdlDocument._();

  factory EdlDocument([void updates(EdlDocumentBuilder b)]) = _$EdlDocument;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(EdlDocumentBuilder b) => b
      ..schemaVersion = EdlDocumentSchemaVersionEnum.valueOf('1.0');

  @BuiltValueSerializer(custom: true)
  static Serializer<EdlDocument> get serializer => _$EdlDocumentSerializer();
}

class _$EdlDocumentSerializer implements PrimitiveSerializer<EdlDocument> {
  @override
  final Iterable<Type> types = const [EdlDocument, _$EdlDocument];

  @override
  final String wireName = r'EdlDocument';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    EdlDocument object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.audio != null) {
      yield r'audio';
      yield serializers.serialize(
        object.audio,
        specifiedType: const FullType(AudioTrack),
      );
    }
    if (object.captions != null) {
      yield r'captions';
      yield serializers.serialize(
        object.captions,
        specifiedType: const FullType(CaptionTrack),
      );
    }
    if (object.output != null) {
      yield r'output';
      yield serializers.serialize(
        object.output,
        specifiedType: const FullType(OutputSettings),
      );
    }
    if (object.overlays != null) {
      yield r'overlays';
      yield serializers.serialize(
        object.overlays,
        specifiedType: const FullType(OverlayTrack),
      );
    }
    if (object.schemaVersion != null) {
      yield r'schema_version';
      yield serializers.serialize(
        object.schemaVersion,
        specifiedType: const FullType(EdlDocumentSchemaVersionEnum),
      );
    }
    if (object.videoClips != null) {
      yield r'video_clips';
      yield serializers.serialize(
        object.videoClips,
        specifiedType: const FullType(BuiltList, [FullType(VideoClipItem)]),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    EdlDocument object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required EdlDocumentBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'audio':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(AudioTrack),
          ) as AudioTrack?;
          if (valueDes == null) continue;
          result.audio.replace(valueDes);
          break;
        case r'captions':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(CaptionTrack),
          ) as CaptionTrack?;
          if (valueDes == null) continue;
          result.captions.replace(valueDes);
          break;
        case r'output':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(OutputSettings),
          ) as OutputSettings?;
          if (valueDes == null) continue;
          result.output.replace(valueDes);
          break;
        case r'overlays':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(OverlayTrack),
          ) as OverlayTrack?;
          if (valueDes == null) continue;
          result.overlays.replace(valueDes);
          break;
        case r'schema_version':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(EdlDocumentSchemaVersionEnum),
          ) as EdlDocumentSchemaVersionEnum?;
          if (valueDes == null) continue;
          result.schemaVersion = valueDes;
          break;
        case r'video_clips':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(VideoClipItem)]),
          ) as BuiltList<VideoClipItem>?;
          if (valueDes == null) continue;
          result.videoClips.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  EdlDocument deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = EdlDocumentBuilder();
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


class EdlDocumentSchemaVersionEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'1.0')
  static const EdlDocumentSchemaVersionEnum n1period0 = _$edlDocumentSchemaVersionEnum_n1period0;

  static Serializer<EdlDocumentSchemaVersionEnum> get serializer => _$edlDocumentSchemaVersionEnumSerializer;

  const EdlDocumentSchemaVersionEnum._(String name): super(name);

  static BuiltSet<EdlDocumentSchemaVersionEnum> get values => _$edlDocumentSchemaVersionEnumValues;
  static EdlDocumentSchemaVersionEnum valueOf(String name) => _$edlDocumentSchemaVersionEnumValueOf(name);
}

