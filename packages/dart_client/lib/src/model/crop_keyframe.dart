//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'crop_keyframe.g.dart';

/// CropKeyframe
///
/// Properties:
/// * [atMs] 
/// * [scale] 
/// * [x] 
/// * [y] 
@BuiltValue()
abstract class CropKeyframe implements Built<CropKeyframe, CropKeyframeBuilder> {
  @BuiltValueField(wireName: r'at_ms')
  int get atMs;

  @BuiltValueField(wireName: r'scale')
  num? get scale;

  @BuiltValueField(wireName: r'x')
  num? get x;

  @BuiltValueField(wireName: r'y')
  num? get y;

  CropKeyframe._();

  factory CropKeyframe([void updates(CropKeyframeBuilder b)]) = _$CropKeyframe;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CropKeyframeBuilder b) => b
      ..scale = 1.0
      ..x = 0.5
      ..y = 0.5;

  @BuiltValueSerializer(custom: true)
  static Serializer<CropKeyframe> get serializer => _$CropKeyframeSerializer();
}

class _$CropKeyframeSerializer implements PrimitiveSerializer<CropKeyframe> {
  @override
  final Iterable<Type> types = const [CropKeyframe, _$CropKeyframe];

  @override
  final String wireName = r'CropKeyframe';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CropKeyframe object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'at_ms';
    yield serializers.serialize(
      object.atMs,
      specifiedType: const FullType(int),
    );
    if (object.scale != null) {
      yield r'scale';
      yield serializers.serialize(
        object.scale,
        specifiedType: const FullType(num),
      );
    }
    if (object.x != null) {
      yield r'x';
      yield serializers.serialize(
        object.x,
        specifiedType: const FullType(num),
      );
    }
    if (object.y != null) {
      yield r'y';
      yield serializers.serialize(
        object.y,
        specifiedType: const FullType(num),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    CropKeyframe object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required CropKeyframeBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'at_ms':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.atMs = valueDes;
          break;
        case r'scale':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(num),
          ) as num?;
          if (valueDes == null) continue;
          result.scale = valueDes;
          break;
        case r'x':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(num),
          ) as num?;
          if (valueDes == null) continue;
          result.x = valueDes;
          break;
        case r'y':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(num),
          ) as num?;
          if (valueDes == null) continue;
          result.y = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  CropKeyframe deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CropKeyframeBuilder();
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


