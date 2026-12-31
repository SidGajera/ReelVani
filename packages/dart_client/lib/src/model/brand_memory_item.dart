//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/json_object.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'brand_memory_item.g.dart';

/// BrandMemoryItem
///
/// Properties:
/// * [key] 
/// * [locked] 
/// * [source_] 
/// * [valueJson] 
@BuiltValue()
abstract class BrandMemoryItem implements Built<BrandMemoryItem, BrandMemoryItemBuilder> {
  @BuiltValueField(wireName: r'key')
  String get key;

  @BuiltValueField(wireName: r'locked')
  bool? get locked;

  @BuiltValueField(wireName: r'source')
  BrandMemoryItemSource_Enum? get source_;
  // enum source_Enum {  user,  last_approved_edit,  };

  @BuiltValueField(wireName: r'value_json')
  BuiltMap<String, JsonObject?> get valueJson;

  BrandMemoryItem._();

  factory BrandMemoryItem([void updates(BrandMemoryItemBuilder b)]) = _$BrandMemoryItem;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(BrandMemoryItemBuilder b) => b
      ..locked = false
      ..source_ = BrandMemoryItemSource_Enum.valueOf('user');

  @BuiltValueSerializer(custom: true)
  static Serializer<BrandMemoryItem> get serializer => _$BrandMemoryItemSerializer();
}

class _$BrandMemoryItemSerializer implements PrimitiveSerializer<BrandMemoryItem> {
  @override
  final Iterable<Type> types = const [BrandMemoryItem, _$BrandMemoryItem];

  @override
  final String wireName = r'BrandMemoryItem';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    BrandMemoryItem object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'key';
    yield serializers.serialize(
      object.key,
      specifiedType: const FullType(String),
    );
    if (object.locked != null) {
      yield r'locked';
      yield serializers.serialize(
        object.locked,
        specifiedType: const FullType(bool),
      );
    }
    if (object.source_ != null) {
      yield r'source';
      yield serializers.serialize(
        object.source_,
        specifiedType: const FullType(BrandMemoryItemSource_Enum),
      );
    }
    yield r'value_json';
    yield serializers.serialize(
      object.valueJson,
      specifiedType: const FullType(BuiltMap, [FullType(String), FullType.nullable(JsonObject)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    BrandMemoryItem object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required BrandMemoryItemBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'key':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.key = valueDes;
          break;
        case r'locked':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.locked = valueDes;
          break;
        case r'source':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BrandMemoryItemSource_Enum),
          ) as BrandMemoryItemSource_Enum?;
          if (valueDes == null) continue;
          result.source_ = valueDes;
          break;
        case r'value_json':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltMap, [FullType(String), FullType.nullable(JsonObject)]),
          ) as BuiltMap<String, JsonObject?>;
          result.valueJson.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  BrandMemoryItem deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = BrandMemoryItemBuilder();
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


class BrandMemoryItemSource_Enum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'user')
  static const BrandMemoryItemSource_Enum user = _$brandMemoryItemSourceEnum_user;
  @BuiltValueEnumConst(wireName: r'last_approved_edit')
  static const BrandMemoryItemSource_Enum lastApprovedEdit = _$brandMemoryItemSourceEnum_lastApprovedEdit;

  static Serializer<BrandMemoryItemSource_Enum> get serializer => _$brandMemoryItemSourceEnumSerializer;

  const BrandMemoryItemSource_Enum._(String name): super(name);

  static BuiltSet<BrandMemoryItemSource_Enum> get values => _$brandMemoryItemSourceEnumValues;
  static BrandMemoryItemSource_Enum valueOf(String name) => _$brandMemoryItemSourceEnumValueOf(name);
}

