//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'route_edit_body.g.dart';

/// RouteEditBody
///
/// Properties:
/// * [enabled] 
/// * [maxCostMicroPerCall] 
/// * [providerOrder] 
/// * [reason] 
@BuiltValue()
abstract class RouteEditBody implements Built<RouteEditBody, RouteEditBodyBuilder> {
  @BuiltValueField(wireName: r'enabled')
  bool? get enabled;

  @BuiltValueField(wireName: r'max_cost_micro_per_call')
  int? get maxCostMicroPerCall;

  @BuiltValueField(wireName: r'provider_order')
  BuiltList<RouteEditBodyProviderOrderEnum> get providerOrder;
  // enum providerOrderEnum {  openai,  gemini,  claude,  };

  @BuiltValueField(wireName: r'reason')
  String? get reason;

  RouteEditBody._();

  factory RouteEditBody([void updates(RouteEditBodyBuilder b)]) = _$RouteEditBody;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(RouteEditBodyBuilder b) => b
      ..enabled = true
      ..maxCostMicroPerCall = 0;

  @BuiltValueSerializer(custom: true)
  static Serializer<RouteEditBody> get serializer => _$RouteEditBodySerializer();
}

class _$RouteEditBodySerializer implements PrimitiveSerializer<RouteEditBody> {
  @override
  final Iterable<Type> types = const [RouteEditBody, _$RouteEditBody];

  @override
  final String wireName = r'RouteEditBody';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    RouteEditBody object, {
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
      specifiedType: const FullType(BuiltList, [FullType(RouteEditBodyProviderOrderEnum)]),
    );
    if (object.reason != null) {
      yield r'reason';
      yield serializers.serialize(
        object.reason,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    RouteEditBody object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required RouteEditBodyBuilder result,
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
            specifiedType: const FullType(BuiltList, [FullType(RouteEditBodyProviderOrderEnum)]),
          ) as BuiltList<RouteEditBodyProviderOrderEnum>;
          result.providerOrder.replace(valueDes);
          break;
        case r'reason':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.reason = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  RouteEditBody deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = RouteEditBodyBuilder();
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


class RouteEditBodyProviderOrderEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'openai')
  static const RouteEditBodyProviderOrderEnum openai = _$routeEditBodyProviderOrderEnum_openai;
  @BuiltValueEnumConst(wireName: r'gemini')
  static const RouteEditBodyProviderOrderEnum gemini = _$routeEditBodyProviderOrderEnum_gemini;
  @BuiltValueEnumConst(wireName: r'claude')
  static const RouteEditBodyProviderOrderEnum claude = _$routeEditBodyProviderOrderEnum_claude;

  static Serializer<RouteEditBodyProviderOrderEnum> get serializer => _$routeEditBodyProviderOrderEnumSerializer;

  const RouteEditBodyProviderOrderEnum._(String name): super(name);

  static BuiltSet<RouteEditBodyProviderOrderEnum> get values => _$routeEditBodyProviderOrderEnumValues;
  static RouteEditBodyProviderOrderEnum valueOf(String name) => _$routeEditBodyProviderOrderEnumValueOf(name);
}

