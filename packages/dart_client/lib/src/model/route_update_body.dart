//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'route_update_body.g.dart';

/// RouteUpdateBody
///
/// Properties:
/// * [enabled] 
/// * [maxCostMicroPerCall] 
/// * [providerOrder] 
@BuiltValue()
abstract class RouteUpdateBody implements Built<RouteUpdateBody, RouteUpdateBodyBuilder> {
  @BuiltValueField(wireName: r'enabled')
  bool? get enabled;

  @BuiltValueField(wireName: r'max_cost_micro_per_call')
  int? get maxCostMicroPerCall;

  @BuiltValueField(wireName: r'provider_order')
  BuiltList<RouteUpdateBodyProviderOrderEnum> get providerOrder;
  // enum providerOrderEnum {  openai,  gemini,  claude,  };

  RouteUpdateBody._();

  factory RouteUpdateBody([void updates(RouteUpdateBodyBuilder b)]) = _$RouteUpdateBody;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(RouteUpdateBodyBuilder b) => b
      ..enabled = true
      ..maxCostMicroPerCall = 0;

  @BuiltValueSerializer(custom: true)
  static Serializer<RouteUpdateBody> get serializer => _$RouteUpdateBodySerializer();
}

class _$RouteUpdateBodySerializer implements PrimitiveSerializer<RouteUpdateBody> {
  @override
  final Iterable<Type> types = const [RouteUpdateBody, _$RouteUpdateBody];

  @override
  final String wireName = r'RouteUpdateBody';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    RouteUpdateBody object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.enabled != null) {
      yield r'enabled';
      yield serializers.serialize(
        object.enabled,
        specifiedType: const FullType(bool),
      );
    }
    if (object.maxCostMicroPerCall != null) {
      yield r'max_cost_micro_per_call';
      yield serializers.serialize(
        object.maxCostMicroPerCall,
        specifiedType: const FullType(int),
      );
    }
    yield r'provider_order';
    yield serializers.serialize(
      object.providerOrder,
      specifiedType: const FullType(BuiltList, [FullType(RouteUpdateBodyProviderOrderEnum)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    RouteUpdateBody object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required RouteUpdateBodyBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'enabled':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.enabled = valueDes;
          break;
        case r'max_cost_micro_per_call':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.maxCostMicroPerCall = valueDes;
          break;
        case r'provider_order':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(RouteUpdateBodyProviderOrderEnum)]),
          ) as BuiltList<RouteUpdateBodyProviderOrderEnum>;
          result.providerOrder.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  RouteUpdateBody deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = RouteUpdateBodyBuilder();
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


class RouteUpdateBodyProviderOrderEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'openai')
  static const RouteUpdateBodyProviderOrderEnum openai = _$routeUpdateBodyProviderOrderEnum_openai;
  @BuiltValueEnumConst(wireName: r'gemini')
  static const RouteUpdateBodyProviderOrderEnum gemini = _$routeUpdateBodyProviderOrderEnum_gemini;
  @BuiltValueEnumConst(wireName: r'claude')
  static const RouteUpdateBodyProviderOrderEnum claude = _$routeUpdateBodyProviderOrderEnum_claude;

  static Serializer<RouteUpdateBodyProviderOrderEnum> get serializer => _$routeUpdateBodyProviderOrderEnumSerializer;

  const RouteUpdateBodyProviderOrderEnum._(String name): super(name);

  static BuiltSet<RouteUpdateBodyProviderOrderEnum> get values => _$routeUpdateBodyProviderOrderEnumValues;
  static RouteUpdateBodyProviderOrderEnum valueOf(String name) => _$routeUpdateBodyProviderOrderEnumValueOf(name);
}

