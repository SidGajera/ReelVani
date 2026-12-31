//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:reelvani_api/src/model/plan_item_response.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'plans_list_response.g.dart';

/// PlansListResponse
///
/// Properties:
/// * [billingEnabled] 
/// * [items] 
@BuiltValue()
abstract class PlansListResponse implements Built<PlansListResponse, PlansListResponseBuilder> {
  @BuiltValueField(wireName: r'billing_enabled')
  bool get billingEnabled;

  @BuiltValueField(wireName: r'items')
  BuiltList<PlanItemResponse> get items;

  PlansListResponse._();

  factory PlansListResponse([void updates(PlansListResponseBuilder b)]) = _$PlansListResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PlansListResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PlansListResponse> get serializer => _$PlansListResponseSerializer();
}

class _$PlansListResponseSerializer implements PrimitiveSerializer<PlansListResponse> {
  @override
  final Iterable<Type> types = const [PlansListResponse, _$PlansListResponse];

  @override
  final String wireName = r'PlansListResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PlansListResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'billing_enabled';
    yield serializers.serialize(
      object.billingEnabled,
      specifiedType: const FullType(bool),
    );
    yield r'items';
    yield serializers.serialize(
      object.items,
      specifiedType: const FullType(BuiltList, [FullType(PlanItemResponse)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    PlansListResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PlansListResponseBuilder result,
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
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(PlanItemResponse)]),
          ) as BuiltList<PlanItemResponse>;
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
  PlansListResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PlansListResponseBuilder();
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


