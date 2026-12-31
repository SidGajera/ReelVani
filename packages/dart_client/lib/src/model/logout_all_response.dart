//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'logout_all_response.g.dart';

/// LogoutAllResponse
///
/// Properties:
/// * [revokedSessions] 
/// * [status] 
@BuiltValue()
abstract class LogoutAllResponse implements Built<LogoutAllResponse, LogoutAllResponseBuilder> {
  @BuiltValueField(wireName: r'revoked_sessions')
  int get revokedSessions;

  @BuiltValueField(wireName: r'status')
  LogoutAllResponseStatusEnum? get status;
  // enum statusEnum {  logged_out_all,  };

  LogoutAllResponse._();

  factory LogoutAllResponse([void updates(LogoutAllResponseBuilder b)]) = _$LogoutAllResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(LogoutAllResponseBuilder b) => b
      ..status = LogoutAllResponseStatusEnum.valueOf('logged_out_all');

  @BuiltValueSerializer(custom: true)
  static Serializer<LogoutAllResponse> get serializer => _$LogoutAllResponseSerializer();
}

class _$LogoutAllResponseSerializer implements PrimitiveSerializer<LogoutAllResponse> {
  @override
  final Iterable<Type> types = const [LogoutAllResponse, _$LogoutAllResponse];

  @override
  final String wireName = r'LogoutAllResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    LogoutAllResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'revoked_sessions';
    yield serializers.serialize(
      object.revokedSessions,
      specifiedType: const FullType(int),
    );
    if (object.status != null) {
      yield r'status';
      yield serializers.serialize(
        object.status,
        specifiedType: const FullType(LogoutAllResponseStatusEnum),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    LogoutAllResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required LogoutAllResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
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
            specifiedType: const FullType.nullable(LogoutAllResponseStatusEnum),
          ) as LogoutAllResponseStatusEnum?;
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
  LogoutAllResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = LogoutAllResponseBuilder();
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


class LogoutAllResponseStatusEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'logged_out_all')
  static const LogoutAllResponseStatusEnum loggedOutAll = _$logoutAllResponseStatusEnum_loggedOutAll;

  static Serializer<LogoutAllResponseStatusEnum> get serializer => _$logoutAllResponseStatusEnumSerializer;

  const LogoutAllResponseStatusEnum._(String name): super(name);

  static BuiltSet<LogoutAllResponseStatusEnum> get values => _$logoutAllResponseStatusEnumValues;
  static LogoutAllResponseStatusEnum valueOf(String name) => _$logoutAllResponseStatusEnumValueOf(name);
}

