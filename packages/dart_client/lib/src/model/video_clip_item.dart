//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:reelvani_api/src/model/crop_keyframe.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'video_clip_item.g.dart';

/// VideoClipItem
///
/// Properties:
/// * [aiGenerated] 
/// * [cropKeyframes] 
/// * [id] 
/// * [inMs] 
/// * [outMs] 
/// * [sourceAssetId] 
/// * [sourceOrigin] 
/// * [speed] 
@BuiltValue()
abstract class VideoClipItem implements Built<VideoClipItem, VideoClipItemBuilder> {
  @BuiltValueField(wireName: r'ai_generated')
  bool? get aiGenerated;

  @BuiltValueField(wireName: r'crop_keyframes')
  BuiltList<CropKeyframe>? get cropKeyframes;

  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'in_ms')
  int get inMs;

  @BuiltValueField(wireName: r'out_ms')
  int get outMs;

  @BuiltValueField(wireName: r'source_asset_id')
  String get sourceAssetId;

  @BuiltValueField(wireName: r'source_origin')
  VideoClipItemSourceOriginEnum? get sourceOrigin;
  // enum sourceOriginEnum {  recorded,  imported,  ai_generated,  };

  @BuiltValueField(wireName: r'speed')
  num? get speed;

  VideoClipItem._();

  factory VideoClipItem([void updates(VideoClipItemBuilder b)]) = _$VideoClipItem;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(VideoClipItemBuilder b) => b
      ..aiGenerated = false
      ..sourceOrigin = VideoClipItemSourceOriginEnum.valueOf('recorded')
      ..speed = 1.0;

  @BuiltValueSerializer(custom: true)
  static Serializer<VideoClipItem> get serializer => _$VideoClipItemSerializer();
}

class _$VideoClipItemSerializer implements PrimitiveSerializer<VideoClipItem> {
  @override
  final Iterable<Type> types = const [VideoClipItem, _$VideoClipItem];

  @override
  final String wireName = r'VideoClipItem';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    VideoClipItem object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.aiGenerated != null) {
      yield r'ai_generated';
      yield serializers.serialize(
        object.aiGenerated,
        specifiedType: const FullType(bool),
      );
    }
    if (object.cropKeyframes != null) {
      yield r'crop_keyframes';
      yield serializers.serialize(
        object.cropKeyframes,
        specifiedType: const FullType(BuiltList, [FullType(CropKeyframe)]),
      );
    }
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'in_ms';
    yield serializers.serialize(
      object.inMs,
      specifiedType: const FullType(int),
    );
    yield r'out_ms';
    yield serializers.serialize(
      object.outMs,
      specifiedType: const FullType(int),
    );
    yield r'source_asset_id';
    yield serializers.serialize(
      object.sourceAssetId,
      specifiedType: const FullType(String),
    );
    if (object.sourceOrigin != null) {
      yield r'source_origin';
      yield serializers.serialize(
        object.sourceOrigin,
        specifiedType: const FullType(VideoClipItemSourceOriginEnum),
      );
    }
    if (object.speed != null) {
      yield r'speed';
      yield serializers.serialize(
        object.speed,
        specifiedType: const FullType(num),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    VideoClipItem object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required VideoClipItemBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'ai_generated':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.aiGenerated = valueDes;
          break;
        case r'crop_keyframes':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(CropKeyframe)]),
          ) as BuiltList<CropKeyframe>?;
          if (valueDes == null) continue;
          result.cropKeyframes.replace(valueDes);
          break;
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'in_ms':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.inMs = valueDes;
          break;
        case r'out_ms':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.outMs = valueDes;
          break;
        case r'source_asset_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.sourceAssetId = valueDes;
          break;
        case r'source_origin':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(VideoClipItemSourceOriginEnum),
          ) as VideoClipItemSourceOriginEnum?;
          if (valueDes == null) continue;
          result.sourceOrigin = valueDes;
          break;
        case r'speed':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(num),
          ) as num?;
          if (valueDes == null) continue;
          result.speed = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  VideoClipItem deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = VideoClipItemBuilder();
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


class VideoClipItemSourceOriginEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'recorded')
  static const VideoClipItemSourceOriginEnum recorded = _$videoClipItemSourceOriginEnum_recorded;
  @BuiltValueEnumConst(wireName: r'imported')
  static const VideoClipItemSourceOriginEnum imported = _$videoClipItemSourceOriginEnum_imported;
  @BuiltValueEnumConst(wireName: r'ai_generated')
  static const VideoClipItemSourceOriginEnum aiGenerated = _$videoClipItemSourceOriginEnum_aiGenerated;

  static Serializer<VideoClipItemSourceOriginEnum> get serializer => _$videoClipItemSourceOriginEnumSerializer;

  const VideoClipItemSourceOriginEnum._(String name): super(name);

  static BuiltSet<VideoClipItemSourceOriginEnum> get values => _$videoClipItemSourceOriginEnumValues;
  static VideoClipItemSourceOriginEnum valueOf(String name) => _$videoClipItemSourceOriginEnumValueOf(name);
}

