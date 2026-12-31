//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'usage_response.g.dart';

/// UsageResponse
///
/// Properties:
/// * [billingEnabled] 
/// * [businessId] 
/// * [limit] 
/// * [maxMinutesPerVideo] 
/// * [planCode] 
/// * [resetsOn] 
/// * [used] 
/// * [watermarkFree] 
@BuiltValue()
abstract class UsageResponse implements Built<UsageResponse, UsageResponseBuilder> {
  @BuiltValueField(wireName: r'billing_enabled')
  bool get billingEnabled;

  @BuiltValueField(wireName: r'business_id')
  String get businessId;

  @BuiltValueField(wireName: r'limit')
  int? get limit;

  @BuiltValueField(wireName: r'max_minutes_per_video')
  int get maxMinutesPerVideo;

  @BuiltValueField(wireName: r'plan_code')
  String get planCode;

  @BuiltValueField(wireName: r'resets_on')
  DateTime get resetsOn;

  @BuiltValueField(wireName: r'used')
  int get used;

  @BuiltValueField(wireName: r'watermark_free')
  bool get watermarkFree;

  UsageResponse._();

  factory UsageResponse([void updates(UsageResponseBuilder b)]) = _$UsageResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(UsageResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<UsageResponse> get serializer => _$UsageResponseSerializer();
}

class _$UsageResponseSerializer implements PrimitiveSerializer<UsageResponse> {
  @override
  final Iterable<Type> types = const [UsageResponse, _$UsageResponse];

  @override
  final String wireName = r'UsageResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    UsageResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'billing_enabled';
    yield serializers.serialize(
      object.billingEnabled,
      specifiedType: const FullType(bool),
    );
    yield r'business_id';
    yield serializers.serialize(
      object.businessId,
      specifiedType: const FullType(String),
    );
    yield r'limit';
    yield object.limit == null ? null : serializers.serialize(
      object.limit,
      specifiedType: const FullType.nullable(int),
    );
    yield r'max_minutes_per_video';
    yield serializers.serialize(
      object.maxMinutesPerVideo,
      specifiedType: const FullType(int),
    );
    yield r'plan_code';
    yield serializers.serialize(
      object.planCode,
      specifiedType: const FullType(String),
    );
    yield r'resets_on';
    yield serializers.serialize(
      object.resetsOn,
      specifiedType: const FullType(DateTime),
    );
    yield r'used';
    yield serializers.serialize(
      object.used,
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
    UsageResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required UsageResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'billing_enabled':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.billingEnabled = valueDes;
          break;
        case r'business_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.businessId = valueDes;
          break;
        case r'limit':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.limit = valueDes;
          break;
        case r'max_minutes_per_video':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.maxMinutesPerVideo = valueDes;
          break;
        case r'plan_code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.planCode = valueDes;
          break;
        case r'resets_on':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.resetsOn = valueDes;
          break;
        case r'used':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.used = valueDes;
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
  UsageResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = UsageResponseBuilder();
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


