//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'route_item.g.dart';

/// RouteItem
///
/// Properties:
/// * [enabled] 
/// * [maxCostMicroPerCall] 
/// * [providerOrder] 
/// * [task] 
/// * [warning] 
@BuiltValue()
abstract class RouteItem implements Built<RouteItem, RouteItemBuilder> {
  @BuiltValueField(wireName: r'enabled')
  bool get enabled;

  @BuiltValueField(wireName: r'max_cost_micro_per_call')
  int get maxCostMicroPerCall;

  @BuiltValueField(wireName: r'provider_order')
  BuiltList<String> get providerOrder;

  @BuiltValueField(wireName: r'task')
  String get task;

  @BuiltValueField(wireName: r'warning')
  String? get warning;

  RouteItem._();

  factory RouteItem([void updates(RouteItemBuilder b)]) = _$RouteItem;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(RouteItemBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<RouteItem> get serializer => _$RouteItemSerializer();
}

class _$RouteItemSerializer implements PrimitiveSerializer<RouteItem> {
  @override
  final Iterable<Type> types = const [RouteItem, _$RouteItem];

  @override
  final String wireName = r'RouteItem';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    RouteItem object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'enabled';
    yield serializers.serialize(
      object.enabled,
      specifiedType: const FullType(bool),
    );
    yield r'max_cost_micro_per_call';
    yield serializers.serialize(
      object.maxCostMicroPerCall,
      specifiedType: const FullType(int),
    );
    yield r'provider_order';
    yield serializers.serialize(
      object.providerOrder,
      specifiedType: const FullType(BuiltList, [FullType(String)]),
    );
    yield r'task';
    yield serializers.serialize(
      object.task,
      specifiedType: const FullType(String),
    );
    if (object.warning != null) {
      yield r'warning';
      yield serializers.serialize(
        object.warning,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    RouteItem object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required RouteItemBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'enabled':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.enabled = valueDes;
          break;
        case r'max_cost_micro_per_call':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.maxCostMicroPerCall = valueDes;
          break;
        case r'provider_order':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.providerOrder.replace(valueDes);
          break;
        case r'task':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.task = valueDes;
          break;
        case r'warning':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.warning = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  RouteItem deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = RouteItemBuilder();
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


