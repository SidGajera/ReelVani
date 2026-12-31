//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'plan_item_response.g.dart';

/// PlanItemResponse
///
/// Properties:
/// * [code] 
/// * [currency] 
/// * [maxMinutesPerVideo] 
/// * [monthlyVideos] 
/// * [pricePaisePlaceholder] 
/// * [watermarkFree] 
@BuiltValue()
abstract class PlanItemResponse implements Built<PlanItemResponse, PlanItemResponseBuilder> {
  @BuiltValueField(wireName: r'code')
  String get code;

  @BuiltValueField(wireName: r'currency')
  String? get currency;

  @BuiltValueField(wireName: r'max_minutes_per_video')
  int get maxMinutesPerVideo;

  @BuiltValueField(wireName: r'monthly_videos')
  int? get monthlyVideos;

  @BuiltValueField(wireName: r'price_paise_placeholder')
  int get pricePaisePlaceholder;

  @BuiltValueField(wireName: r'watermark_free')
  bool get watermarkFree;

  PlanItemResponse._();

  factory PlanItemResponse([void updates(PlanItemResponseBuilder b)]) = _$PlanItemResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PlanItemResponseBuilder b) => b
      ..currency = 'INR';

  @BuiltValueSerializer(custom: true)
  static Serializer<PlanItemResponse> get serializer => _$PlanItemResponseSerializer();
}

class _$PlanItemResponseSerializer implements PrimitiveSerializer<PlanItemResponse> {
  @override
  final Iterable<Type> types = const [PlanItemResponse, _$PlanItemResponse];

  @override
  final String wireName = r'PlanItemResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PlanItemResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'code';
    yield serializers.serialize(
      object.code,
      specifiedType: const FullType(String),
    );
    if (object.currency != null) {
      yield r'currency';
      yield serializers.serialize(
        object.currency,
        specifiedType: const FullType(String),
      );
    }
    yield r'max_minutes_per_video';
    yield serializers.serialize(
      object.maxMinutesPerVideo,
      specifiedType: const FullType(int),
    );
    yield r'monthly_videos';
    yield object.monthlyVideos == null ? null : serializers.serialize(
      object.monthlyVideos,
      specifiedType: const FullType.nullable(int),
    );
    yield r'price_paise_placeholder';
    yield serializers.serialize(
      object.pricePaisePlaceholder,
      specifiedType: const FullType(int),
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
    PlanItemResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PlanItemResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.code = valueDes;
          break;
        case r'currency':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.currency = valueDes;
          break;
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
        case r'price_paise_placeholder':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.pricePaisePlaceholder = valueDes;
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
  PlanItemResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PlanItemResponseBuilder();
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


