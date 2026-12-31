//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:reelvani_api/src/model/brand_memory_item.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'brand_memory_list_response.g.dart';

/// BrandMemoryListResponse
///
/// Properties:
/// * [businessId] 
/// * [items] 
@BuiltValue()
abstract class BrandMemoryListResponse implements Built<BrandMemoryListResponse, BrandMemoryListResponseBuilder> {
  @BuiltValueField(wireName: r'business_id')
  String get businessId;

  @BuiltValueField(wireName: r'items')
  BuiltList<BrandMemoryItem>? get items;

  BrandMemoryListResponse._();

  factory BrandMemoryListResponse([void updates(BrandMemoryListResponseBuilder b)]) = _$BrandMemoryListResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(BrandMemoryListResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<BrandMemoryListResponse> get serializer => _$BrandMemoryListResponseSerializer();
}

class _$BrandMemoryListResponseSerializer implements PrimitiveSerializer<BrandMemoryListResponse> {
  @override
  final Iterable<Type> types = const [BrandMemoryListResponse, _$BrandMemoryListResponse];

  @override
  final String wireName = r'BrandMemoryListResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    BrandMemoryListResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'business_id';
    yield serializers.serialize(
      object.businessId,
      specifiedType: const FullType(String),
    );
    if (object.items != null) {
      yield r'items';
      yield serializers.serialize(
        object.items,
        specifiedType: const FullType(BuiltList, [FullType(BrandMemoryItem)]),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    BrandMemoryListResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required BrandMemoryListResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'business_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.businessId = valueDes;
          break;
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(BrandMemoryItem)]),
          ) as BuiltList<BrandMemoryItem>?;
          if (valueDes == null) continue;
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
  BrandMemoryListResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = BrandMemoryListResponseBuilder();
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


