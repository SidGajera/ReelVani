//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:reelvani_api/src/model/business_response.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'business_list_response.g.dart';

/// BusinessListResponse
///
/// Properties:
/// * [items] 
@BuiltValue()
abstract class BusinessListResponse implements Built<BusinessListResponse, BusinessListResponseBuilder> {
  @BuiltValueField(wireName: r'items')
  BuiltList<BusinessResponse>? get items;

  BusinessListResponse._();

  factory BusinessListResponse([void updates(BusinessListResponseBuilder b)]) = _$BusinessListResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(BusinessListResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<BusinessListResponse> get serializer => _$BusinessListResponseSerializer();
}

class _$BusinessListResponseSerializer implements PrimitiveSerializer<BusinessListResponse> {
  @override
  final Iterable<Type> types = const [BusinessListResponse, _$BusinessListResponse];

  @override
  final String wireName = r'BusinessListResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    BusinessListResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.items != null) {
      yield r'items';
      yield serializers.serialize(
        object.items,
        specifiedType: const FullType(BuiltList, [FullType(BusinessResponse)]),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    BusinessListResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required BusinessListResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(BusinessResponse)]),
          ) as BuiltList<BusinessResponse>?;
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
  BusinessListResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = BusinessListResponseBuilder();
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


