//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'logout_response.g.dart';

/// LogoutResponse
///
/// Properties:
/// * [status] 
@BuiltValue()
abstract class LogoutResponse implements Built<LogoutResponse, LogoutResponseBuilder> {
  @BuiltValueField(wireName: r'status')
  LogoutResponseStatusEnum? get status;
  // enum statusEnum {  logged_out,  };

  LogoutResponse._();

  factory LogoutResponse([void updates(LogoutResponseBuilder b)]) = _$LogoutResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(LogoutResponseBuilder b) => b
      ..status = LogoutResponseStatusEnum.valueOf('logged_out');

  @BuiltValueSerializer(custom: true)
  static Serializer<LogoutResponse> get serializer => _$LogoutResponseSerializer();
}

class _$LogoutResponseSerializer implements PrimitiveSerializer<LogoutResponse> {
  @override
  final Iterable<Type> types = const [LogoutResponse, _$LogoutResponse];

  @override
  final String wireName = r'LogoutResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    LogoutResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.status != null) {
      yield r'status';
      yield serializers.serialize(
        object.status,
        specifiedType: const FullType(LogoutResponseStatusEnum),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    LogoutResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required LogoutResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(LogoutResponseStatusEnum),
          ) as LogoutResponseStatusEnum?;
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
  LogoutResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = LogoutResponseBuilder();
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


class LogoutResponseStatusEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'logged_out')
  static const LogoutResponseStatusEnum loggedOut = _$logoutResponseStatusEnum_loggedOut;

  static Serializer<LogoutResponseStatusEnum> get serializer => _$logoutResponseStatusEnumSerializer;

  const LogoutResponseStatusEnum._(String name): super(name);

  static BuiltSet<LogoutResponseStatusEnum> get values => _$logoutResponseStatusEnumValues;
  static LogoutResponseStatusEnum valueOf(String name) => _$logoutResponseStatusEnumValueOf(name);
}

