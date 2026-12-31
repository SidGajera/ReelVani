//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'admin_ticket_reply_body.g.dart';

/// AdminTicketReplyBody
///
/// Properties:
/// * [body] 
/// * [isInternal] 
@BuiltValue()
abstract class AdminTicketReplyBody implements Built<AdminTicketReplyBody, AdminTicketReplyBodyBuilder> {
  @BuiltValueField(wireName: r'body')
  String get body;

  @BuiltValueField(wireName: r'is_internal')
  bool? get isInternal;

  AdminTicketReplyBody._();

  factory AdminTicketReplyBody([void updates(AdminTicketReplyBodyBuilder b)]) = _$AdminTicketReplyBody;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AdminTicketReplyBodyBuilder b) => b
      ..isInternal = false;

  @BuiltValueSerializer(custom: true)
  static Serializer<AdminTicketReplyBody> get serializer => _$AdminTicketReplyBodySerializer();
}

class _$AdminTicketReplyBodySerializer implements PrimitiveSerializer<AdminTicketReplyBody> {
  @override
  final Iterable<Type> types = const [AdminTicketReplyBody, _$AdminTicketReplyBody];

  @override
  final String wireName = r'AdminTicketReplyBody';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AdminTicketReplyBody object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'body';
    yield serializers.serialize(
      object.body,
      specifiedType: const FullType(String),
    );
    if (object.isInternal != null) {
      yield r'is_internal';
      yield serializers.serialize(
        object.isInternal,
        specifiedType: const FullType(bool),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    AdminTicketReplyBody object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AdminTicketReplyBodyBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'body':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.body = valueDes;
          break;
        case r'is_internal':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.isInternal = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AdminTicketReplyBody deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AdminTicketReplyBodyBuilder();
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


