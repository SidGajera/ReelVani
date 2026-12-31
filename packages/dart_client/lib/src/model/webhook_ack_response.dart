//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'webhook_ack_response.g.dart';

/// WebhookAckResponse
///
/// Properties:
/// * [eventId] 
/// * [provider] 
/// * [status] 
@BuiltValue()
abstract class WebhookAckResponse implements Built<WebhookAckResponse, WebhookAckResponseBuilder> {
  @BuiltValueField(wireName: r'event_id')
  String get eventId;

  @BuiltValueField(wireName: r'provider')
  String? get provider;

  @BuiltValueField(wireName: r'status')
  WebhookAckResponseStatusEnum get status;
  // enum statusEnum {  accepted,  duplicate,  ignored,  };

  WebhookAckResponse._();

  factory WebhookAckResponse([void updates(WebhookAckResponseBuilder b)]) = _$WebhookAckResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(WebhookAckResponseBuilder b) => b
      ..provider = 'razorpay';

  @BuiltValueSerializer(custom: true)
  static Serializer<WebhookAckResponse> get serializer => _$WebhookAckResponseSerializer();
}

class _$WebhookAckResponseSerializer implements PrimitiveSerializer<WebhookAckResponse> {
  @override
  final Iterable<Type> types = const [WebhookAckResponse, _$WebhookAckResponse];

  @override
  final String wireName = r'WebhookAckResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    WebhookAckResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'event_id';
    yield serializers.serialize(
      object.eventId,
      specifiedType: const FullType(String),
    );
    if (object.provider != null) {
      yield r'provider';
      yield serializers.serialize(
        object.provider,
        specifiedType: const FullType(String),
      );
    }
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(WebhookAckResponseStatusEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    WebhookAckResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required WebhookAckResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'event_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.eventId = valueDes;
          break;
        case r'provider':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.provider = valueDes;
          break;
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(WebhookAckResponseStatusEnum),
          ) as WebhookAckResponseStatusEnum;
          result.status = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  WebhookAckResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = WebhookAckResponseBuilder();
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


class WebhookAckResponseStatusEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'accepted')
  static const WebhookAckResponseStatusEnum accepted = _$webhookAckResponseStatusEnum_accepted;
  @BuiltValueEnumConst(wireName: r'duplicate')
  static const WebhookAckResponseStatusEnum duplicate = _$webhookAckResponseStatusEnum_duplicate;
  @BuiltValueEnumConst(wireName: r'ignored')
  static const WebhookAckResponseStatusEnum ignored = _$webhookAckResponseStatusEnum_ignored;

  static Serializer<WebhookAckResponseStatusEnum> get serializer => _$webhookAckResponseStatusEnumSerializer;

  const WebhookAckResponseStatusEnum._(String name): super(name);

  static BuiltSet<WebhookAckResponseStatusEnum> get values => _$webhookAckResponseStatusEnumValues;
  static WebhookAckResponseStatusEnum valueOf(String name) => _$webhookAckResponseStatusEnumValueOf(name);
}

