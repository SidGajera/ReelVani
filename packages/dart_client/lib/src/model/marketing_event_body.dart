//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'marketing_event_body.g.dart';

/// MarketingEventBody
///
/// Properties:
/// * [eventName] 
/// * [label] 
/// * [path] 
/// * [referrerHost] 
@BuiltValue()
abstract class MarketingEventBody implements Built<MarketingEventBody, MarketingEventBodyBuilder> {
  @BuiltValueField(wireName: r'event_name')
  MarketingEventBodyEventNameEnum get eventName;
  // enum eventNameEnum {  page_view,  cta_click,  waitlist_submit,  };

  @BuiltValueField(wireName: r'label')
  String? get label;

  @BuiltValueField(wireName: r'path')
  String get path;

  @BuiltValueField(wireName: r'referrer_host')
  String? get referrerHost;

  MarketingEventBody._();

  factory MarketingEventBody([void updates(MarketingEventBodyBuilder b)]) = _$MarketingEventBody;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MarketingEventBodyBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<MarketingEventBody> get serializer => _$MarketingEventBodySerializer();
}

class _$MarketingEventBodySerializer implements PrimitiveSerializer<MarketingEventBody> {
  @override
  final Iterable<Type> types = const [MarketingEventBody, _$MarketingEventBody];

  @override
  final String wireName = r'MarketingEventBody';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    MarketingEventBody object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'event_name';
    yield serializers.serialize(
      object.eventName,
      specifiedType: const FullType(MarketingEventBodyEventNameEnum),
    );
    if (object.label != null) {
      yield r'label';
      yield serializers.serialize(
        object.label,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'path';
    yield serializers.serialize(
      object.path,
      specifiedType: const FullType(String),
    );
    if (object.referrerHost != null) {
      yield r'referrer_host';
      yield serializers.serialize(
        object.referrerHost,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    MarketingEventBody object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required MarketingEventBodyBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'event_name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(MarketingEventBodyEventNameEnum),
          ) as MarketingEventBodyEventNameEnum;
          result.eventName = valueDes;
          break;
        case r'label':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.label = valueDes;
          break;
        case r'path':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.path = valueDes;
          break;
        case r'referrer_host':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.referrerHost = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  MarketingEventBody deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MarketingEventBodyBuilder();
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


class MarketingEventBodyEventNameEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'page_view')
  static const MarketingEventBodyEventNameEnum pageView = _$marketingEventBodyEventNameEnum_pageView;
  @BuiltValueEnumConst(wireName: r'cta_click')
  static const MarketingEventBodyEventNameEnum ctaClick = _$marketingEventBodyEventNameEnum_ctaClick;
  @BuiltValueEnumConst(wireName: r'waitlist_submit')
  static const MarketingEventBodyEventNameEnum waitlistSubmit = _$marketingEventBodyEventNameEnum_waitlistSubmit;

  static Serializer<MarketingEventBodyEventNameEnum> get serializer => _$marketingEventBodyEventNameEnumSerializer;

  const MarketingEventBodyEventNameEnum._(String name): super(name);

  static BuiltSet<MarketingEventBodyEventNameEnum> get values => _$marketingEventBodyEventNameEnumValues;
  static MarketingEventBodyEventNameEnum valueOf(String name) => _$marketingEventBodyEventNameEnumValueOf(name);
}

