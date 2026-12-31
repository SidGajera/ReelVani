//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:reelvani_api/src/model/brand_memory_item.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'brand_memory_put_body.g.dart';

/// BrandMemoryPutBody
///
/// Properties:
/// * [items] 
@BuiltValue()
abstract class BrandMemoryPutBody implements Built<BrandMemoryPutBody, BrandMemoryPutBodyBuilder> {
  @BuiltValueField(wireName: r'items')
  BuiltList<BrandMemoryItem> get items;

  BrandMemoryPutBody._();

  factory BrandMemoryPutBody([void updates(BrandMemoryPutBodyBuilder b)]) = _$BrandMemoryPutBody;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(BrandMemoryPutBodyBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<BrandMemoryPutBody> get serializer => _$BrandMemoryPutBodySerializer();
}

class _$BrandMemoryPutBodySerializer implements PrimitiveSerializer<BrandMemoryPutBody> {
  @override
  final Iterable<Type> types = const [BrandMemoryPutBody, _$BrandMemoryPutBody];

  @override
  final String wireName = r'BrandMemoryPutBody';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    BrandMemoryPutBody object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'items';
    yield serializers.serialize(
      object.items,
      specifiedType: const FullType(BuiltList, [FullType(BrandMemoryItem)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    BrandMemoryPutBody object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required BrandMemoryPutBodyBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(BrandMemoryItem)]),
          ) as BuiltList<BrandMemoryItem>;
          result.items.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  BrandMemoryPutBody deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = BrandMemoryPutBodyBuilder();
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


