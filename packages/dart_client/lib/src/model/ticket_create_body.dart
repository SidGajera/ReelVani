//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:reelvani_api/src/model/ticket_context_meta.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'ticket_create_body.g.dart';

/// TicketCreateBody
///
/// Properties:
/// * [businessId] 
/// * [context] 
/// * [message] 
/// * [priority] 
/// * [sectionCode] 
/// * [subject] 
/// * [whatsappNotifyAllowed] 
@BuiltValue()
abstract class TicketCreateBody implements Built<TicketCreateBody, TicketCreateBodyBuilder> {
  @BuiltValueField(wireName: r'business_id')
  String? get businessId;

  @BuiltValueField(wireName: r'context')
  TicketContextMeta? get context;

  @BuiltValueField(wireName: r'message')
  String get message;

  @BuiltValueField(wireName: r'priority')
  TicketCreateBodyPriorityEnum? get priority;
  // enum priorityEnum {  low,  normal,  high,  urgent,  };

  @BuiltValueField(wireName: r'section_code')
  String get sectionCode;

  @BuiltValueField(wireName: r'subject')
  String get subject;

  @BuiltValueField(wireName: r'whatsapp_notify_allowed')
  bool? get whatsappNotifyAllowed;

  TicketCreateBody._();

  factory TicketCreateBody([void updates(TicketCreateBodyBuilder b)]) = _$TicketCreateBody;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(TicketCreateBodyBuilder b) => b
      ..priority = TicketCreateBodyPriorityEnum.valueOf('normal')
      ..whatsappNotifyAllowed = false;

  @BuiltValueSerializer(custom: true)
  static Serializer<TicketCreateBody> get serializer => _$TicketCreateBodySerializer();
}

class _$TicketCreateBodySerializer implements PrimitiveSerializer<TicketCreateBody> {
  @override
  final Iterable<Type> types = const [TicketCreateBody, _$TicketCreateBody];

  @override
  final String wireName = r'TicketCreateBody';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    TicketCreateBody object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.businessId != null) {
      yield r'business_id';
      yield serializers.serialize(
        object.businessId,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.context != null) {
      yield r'context';
      yield serializers.serialize(
        object.context,
        specifiedType: const FullType(TicketContextMeta),
      );
    }
    yield r'message';
    yield serializers.serialize(
      object.message,
      specifiedType: const FullType(String),
    );
    if (object.priority != null) {
      yield r'priority';
      yield serializers.serialize(
        object.priority,
        specifiedType: const FullType(TicketCreateBodyPriorityEnum),
      );
    }
    yield r'section_code';
    yield serializers.serialize(
      object.sectionCode,
      specifiedType: const FullType(String),
    );
    yield r'subject';
    yield serializers.serialize(
      object.subject,
      specifiedType: const FullType(String),
    );
    if (object.whatsappNotifyAllowed != null) {
      yield r'whatsapp_notify_allowed';
      yield serializers.serialize(
        object.whatsappNotifyAllowed,
        specifiedType: const FullType(bool),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    TicketCreateBody object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required TicketCreateBodyBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'business_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.businessId = valueDes;
          break;
        case r'context':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(TicketContextMeta),
          ) as TicketContextMeta?;
          if (valueDes == null) continue;
          result.context.replace(valueDes);
          break;
        case r'message':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.message = valueDes;
          break;
        case r'priority':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(TicketCreateBodyPriorityEnum),
          ) as TicketCreateBodyPriorityEnum?;
          if (valueDes == null) continue;
          result.priority = valueDes;
          break;
        case r'section_code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.sectionCode = valueDes;
          break;
        case r'subject':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.subject = valueDes;
          break;
        case r'whatsapp_notify_allowed':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.whatsappNotifyAllowed = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  TicketCreateBody deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = TicketCreateBodyBuilder();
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


class TicketCreateBodyPriorityEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'low')
  static const TicketCreateBodyPriorityEnum low = _$ticketCreateBodyPriorityEnum_low;
  @BuiltValueEnumConst(wireName: r'normal')
  static const TicketCreateBodyPriorityEnum normal = _$ticketCreateBodyPriorityEnum_normal;
  @BuiltValueEnumConst(wireName: r'high')
  static const TicketCreateBodyPriorityEnum high = _$ticketCreateBodyPriorityEnum_high;
  @BuiltValueEnumConst(wireName: r'urgent')
  static const TicketCreateBodyPriorityEnum urgent = _$ticketCreateBodyPriorityEnum_urgent;

  static Serializer<TicketCreateBodyPriorityEnum> get serializer => _$ticketCreateBodyPriorityEnumSerializer;

  const TicketCreateBodyPriorityEnum._(String name): super(name);

  static BuiltSet<TicketCreateBodyPriorityEnum> get values => _$ticketCreateBodyPriorityEnumValues;
  static TicketCreateBodyPriorityEnum valueOf(String name) => _$ticketCreateBodyPriorityEnumValueOf(name);
}

