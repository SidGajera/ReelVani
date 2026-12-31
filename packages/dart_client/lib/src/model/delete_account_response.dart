//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'delete_account_response.g.dart';

/// DeleteAccountResponse
///
/// Properties:
/// * [deletionScheduledFor] 
/// * [revokedSessions] 
/// * [status] 
@BuiltValue()
abstract class DeleteAccountResponse implements Built<DeleteAccountResponse, DeleteAccountResponseBuilder> {
  @BuiltValueField(wireName: r'deletion_scheduled_for')
  DateTime get deletionScheduledFor;

  @BuiltValueField(wireName: r'revoked_sessions')
  int get revokedSessions;

  @BuiltValueField(wireName: r'status')
  DeleteAccountResponseStatusEnum? get status;
  // enum statusEnum {  scheduled,  };

  DeleteAccountResponse._();

  factory DeleteAccountResponse([void updates(DeleteAccountResponseBuilder b)]) = _$DeleteAccountResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(DeleteAccountResponseBuilder b) => b
      ..status = DeleteAccountResponseStatusEnum.valueOf('scheduled');

  @BuiltValueSerializer(custom: true)
  static Serializer<DeleteAccountResponse> get serializer => _$DeleteAccountResponseSerializer();
}

class _$DeleteAccountResponseSerializer implements PrimitiveSerializer<DeleteAccountResponse> {
  @override
  final Iterable<Type> types = const [DeleteAccountResponse, _$DeleteAccountResponse];

  @override
  final String wireName = r'DeleteAccountResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    DeleteAccountResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'deletion_scheduled_for';
    yield serializers.serialize(
      object.deletionScheduledFor,
      specifiedType: const FullType(DateTime),
    );
    yield r'revoked_sessions';
    yield serializers.serialize(
      object.revokedSessions,
      specifiedType: const FullType(int),
    );
    if (object.status != null) {
      yield r'status';
      yield serializers.serialize(
        object.status,
        specifiedType: const FullType(DeleteAccountResponseStatusEnum),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    DeleteAccountResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required DeleteAccountResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'deletion_scheduled_for':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.deletionScheduledFor = valueDes;
          break;
        case r'revoked_sessions':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.revokedSessions = valueDes;
          break;
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DeleteAccountResponseStatusEnum),
          ) as DeleteAccountResponseStatusEnum?;
          if (valueDes == null) continue;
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
  DeleteAccountResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = DeleteAccountResponseBuilder();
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


class DeleteAccountResponseStatusEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'scheduled')
  static const DeleteAccountResponseStatusEnum scheduled = _$deleteAccountResponseStatusEnum_scheduled;

  static Serializer<DeleteAccountResponseStatusEnum> get serializer => _$deleteAccountResponseStatusEnumSerializer;

  const DeleteAccountResponseStatusEnum._(String name): super(name);

  static BuiltSet<DeleteAccountResponseStatusEnum> get values => _$deleteAccountResponseStatusEnumValues;
  static DeleteAccountResponseStatusEnum valueOf(String name) => _$deleteAccountResponseStatusEnumValueOf(name);
}

