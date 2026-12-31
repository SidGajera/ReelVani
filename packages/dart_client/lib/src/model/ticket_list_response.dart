//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:reelvani_api/src/model/ticket_summary_response.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'ticket_list_response.g.dart';

/// TicketListResponse
///
/// Properties:
/// * [items] 
@BuiltValue()
abstract class TicketListResponse implements Built<TicketListResponse, TicketListResponseBuilder> {
  @BuiltValueField(wireName: r'items')
  BuiltList<TicketSummaryResponse> get items;

  TicketListResponse._();

  factory TicketListResponse([void updates(TicketListResponseBuilder b)]) = _$TicketListResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(TicketListResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<TicketListResponse> get serializer => _$TicketListResponseSerializer();
}

class _$TicketListResponseSerializer implements PrimitiveSerializer<TicketListResponse> {
  @override
  final Iterable<Type> types = const [TicketListResponse, _$TicketListResponse];

  @override
  final String wireName = r'TicketListResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    TicketListResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'items';
    yield serializers.serialize(
      object.items,
      specifiedType: const FullType(BuiltList, [FullType(TicketSummaryResponse)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    TicketListResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required TicketListResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(TicketSummaryResponse)]),
          ) as BuiltList<TicketSummaryResponse>;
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
  TicketListResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = TicketListResponseBuilder();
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


