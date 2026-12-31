//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'ticket_section_response.g.dart';

/// TicketSectionResponse
///
/// Properties:
/// * [code] 
/// * [firstReplyGoalMinutes] 
/// * [label] 
@BuiltValue()
abstract class TicketSectionResponse implements Built<TicketSectionResponse, TicketSectionResponseBuilder> {
  @BuiltValueField(wireName: r'code')
  String get code;

  @BuiltValueField(wireName: r'first_reply_goal_minutes')
  int get firstReplyGoalMinutes;

  @BuiltValueField(wireName: r'label')
  String get label;

  TicketSectionResponse._();

  factory TicketSectionResponse([void updates(TicketSectionResponseBuilder b)]) = _$TicketSectionResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(TicketSectionResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<TicketSectionResponse> get serializer => _$TicketSectionResponseSerializer();
}

class _$TicketSectionResponseSerializer implements PrimitiveSerializer<TicketSectionResponse> {
  @override
  final Iterable<Type> types = const [TicketSectionResponse, _$TicketSectionResponse];

  @override
  final String wireName = r'TicketSectionResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    TicketSectionResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'code';
    yield serializers.serialize(
      object.code,
      specifiedType: const FullType(String),
    );
    yield r'first_reply_goal_minutes';
    yield serializers.serialize(
      object.firstReplyGoalMinutes,
      specifiedType: const FullType(int),
    );
    yield r'label';
    yield serializers.serialize(
      object.label,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    TicketSectionResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required TicketSectionResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.code = valueDes;
          break;
        case r'first_reply_goal_minutes':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.firstReplyGoalMinutes = valueDes;
          break;
        case r'label':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.label = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  TicketSectionResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = TicketSectionResponseBuilder();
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


