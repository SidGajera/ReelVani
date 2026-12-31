//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:reelvani_api/src/model/asset_list_item.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'asset_list_response.g.dart';

/// AssetListResponse
///
/// Properties:
/// * [items] 
/// * [nextCursor] 
@BuiltValue()
abstract class AssetListResponse implements Built<AssetListResponse, AssetListResponseBuilder> {
  @BuiltValueField(wireName: r'items')
  BuiltList<AssetListItem>? get items;

  @BuiltValueField(wireName: r'next_cursor')
  String? get nextCursor;

  AssetListResponse._();

  factory AssetListResponse([void updates(AssetListResponseBuilder b)]) = _$AssetListResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AssetListResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AssetListResponse> get serializer => _$AssetListResponseSerializer();
}

class _$AssetListResponseSerializer implements PrimitiveSerializer<AssetListResponse> {
  @override
  final Iterable<Type> types = const [AssetListResponse, _$AssetListResponse];

  @override
  final String wireName = r'AssetListResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AssetListResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.items != null) {
      yield r'items';
      yield serializers.serialize(
        object.items,
        specifiedType: const FullType(BuiltList, [FullType(AssetListItem)]),
      );
    }
    if (object.nextCursor != null) {
      yield r'next_cursor';
      yield serializers.serialize(
        object.nextCursor,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    AssetListResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AssetListResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(AssetListItem)]),
          ) as BuiltList<AssetListItem>?;
          if (valueDes == null) continue;
          result.items.replace(valueDes);
          break;
        case r'next_cursor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.nextCursor = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AssetListResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AssetListResponseBuilder();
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


