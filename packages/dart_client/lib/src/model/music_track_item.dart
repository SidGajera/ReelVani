//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'music_track_item.g.dart';

/// MusicTrackItem
///
/// Properties:
/// * [bpm] 
/// * [durationMs] 
/// * [id] 
/// * [licenceId] 
/// * [mood] 
/// * [storageKey] 
/// * [title] 
@BuiltValue()
abstract class MusicTrackItem implements Built<MusicTrackItem, MusicTrackItemBuilder> {
  @BuiltValueField(wireName: r'bpm')
  int? get bpm;

  @BuiltValueField(wireName: r'duration_ms')
  int get durationMs;

  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'licence_id')
  String get licenceId;

  @BuiltValueField(wireName: r'mood')
  String get mood;

  @BuiltValueField(wireName: r'storage_key')
  String get storageKey;

  @BuiltValueField(wireName: r'title')
  String get title;

  MusicTrackItem._();

  factory MusicTrackItem([void updates(MusicTrackItemBuilder b)]) = _$MusicTrackItem;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MusicTrackItemBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<MusicTrackItem> get serializer => _$MusicTrackItemSerializer();
}

class _$MusicTrackItemSerializer implements PrimitiveSerializer<MusicTrackItem> {
  @override
  final Iterable<Type> types = const [MusicTrackItem, _$MusicTrackItem];

  @override
  final String wireName = r'MusicTrackItem';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    MusicTrackItem object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.bpm != null) {
      yield r'bpm';
      yield serializers.serialize(
        object.bpm,
        specifiedType: const FullType.nullable(int),
      );
    }
    yield r'duration_ms';
    yield serializers.serialize(
      object.durationMs,
      specifiedType: const FullType(int),
    );
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'licence_id';
    yield serializers.serialize(
      object.licenceId,
      specifiedType: const FullType(String),
    );
    yield r'mood';
    yield serializers.serialize(
      object.mood,
      specifiedType: const FullType(String),
    );
    yield r'storage_key';
    yield serializers.serialize(
      object.storageKey,
      specifiedType: const FullType(String),
    );
    yield r'title';
    yield serializers.serialize(
      object.title,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    MusicTrackItem object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required MusicTrackItemBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'bpm':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.bpm = valueDes;
          break;
        case r'duration_ms':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.durationMs = valueDes;
          break;
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'licence_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.licenceId = valueDes;
          break;
        case r'mood':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.mood = valueDes;
          break;
        case r'storage_key':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.storageKey = valueDes;
          break;
        case r'title':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.title = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  MusicTrackItem deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MusicTrackItemBuilder();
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


