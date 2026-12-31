//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'plan_update_body.g.dart';

/// PlanUpdateBody
///
/// Properties:
/// * [maxMinutesPerVideo] 
/// * [monthlyVideos] 
/// * [reason] 
/// * [watermarkFree] 
@BuiltValue()
abstract class PlanUpdateBody implements Built<PlanUpdateBody, PlanUpdateBodyBuilder> {
  @BuiltValueField(wireName: r'max_minutes_per_video')
  int get maxMinutesPerVideo;

  @BuiltValueField(wireName: r'monthly_videos')
  int? get monthlyVideos;

  @BuiltValueField(wireName: r'reason')
  String get reason;

  @BuiltValueField(wireName: r'watermark_free')
  bool get watermarkFree;

  PlanUpdateBody._();

  factory PlanUpdateBody([void updates(PlanUpdateBodyBuilder b)]) = _$PlanUpdateBody;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PlanUpdateBodyBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PlanUpdateBody> get serializer => _$PlanUpdateBodySerializer();
}

class _$PlanUpdateBodySerializer implements PrimitiveSerializer<PlanUpdateBody> {
  @override
  final Iterable<Type> types = const [PlanUpdateBody, _$PlanUpdateBody];

  @override
  final String wireName = r'PlanUpdateBody';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PlanUpdateBody object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'max_minutes_per_video';
    yield serializers.serialize(
      object.maxMinutesPerVideo,
      specifiedType: const FullType(int),
    );
    if (object.monthlyVideos != null) {
      yield r'monthly_videos';
      yield serializers.serialize(
        object.monthlyVideos,
        specifiedType: const FullType.nullable(int),
      );
    }
    yield r'reason';
    yield serializers.serialize(
      object.reason,
      specifiedType: const FullType(String),
    );
    yield r'watermark_free';
    yield serializers.serialize(
      object.watermarkFree,
      specifiedType: const FullType(bool),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    PlanUpdateBody object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PlanUpdateBodyBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'max_minutes_per_video':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.maxMinutesPerVideo = valueDes;
          break;
        case r'monthly_videos':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.monthlyVideos = valueDes;
          break;
        case r'reason':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.reason = valueDes;
          break;
        case r'watermark_free':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.watermarkFree = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  PlanUpdateBody deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PlanUpdateBodyBuilder();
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


