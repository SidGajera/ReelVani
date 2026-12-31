//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'ticket_context_meta.g.dart';

/// TicketContextMeta
///
/// Properties:
/// * [appVersion] 
/// * [device] 
/// * [lastJobId] 
@BuiltValue()
abstract class TicketContextMeta implements Built<TicketContextMeta, TicketContextMetaBuilder> {
  @BuiltValueField(wireName: r'app_version')
  String? get appVersion;

  @BuiltValueField(wireName: r'device')
  String? get device;

  @BuiltValueField(wireName: r'last_job_id')
  String? get lastJobId;

  TicketContextMeta._();

  factory TicketContextMeta([void updates(TicketContextMetaBuilder b)]) = _$TicketContextMeta;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(TicketContextMetaBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<TicketContextMeta> get serializer => _$TicketContextMetaSerializer();
}

class _$TicketContextMetaSerializer implements PrimitiveSerializer<TicketContextMeta> {
  @override
  final Iterable<Type> types = const [TicketContextMeta, _$TicketContextMeta];

  @override
  final String wireName = r'TicketContextMeta';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    TicketContextMeta object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.appVersion != null) {
      yield r'app_version';
      yield serializers.serialize(
        object.appVersion,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.device != null) {
      yield r'device';
      yield serializers.serialize(
        object.device,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.lastJobId != null) {
      yield r'last_job_id';
      yield serializers.serialize(
        object.lastJobId,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    TicketContextMeta object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required TicketContextMetaBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'app_version':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.appVersion = valueDes;
          break;
        case r'device':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.device = valueDes;
          break;
        case r'last_job_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.lastJobId = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  TicketContextMeta deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = TicketContextMetaBuilder();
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


