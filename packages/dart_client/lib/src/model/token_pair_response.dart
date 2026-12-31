//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'token_pair_response.g.dart';

/// TokenPairResponse
///
/// Properties:
/// * [accessToken] 
/// * [expiresInSeconds] 
/// * [isNewUser] 
/// * [refreshToken] 
/// * [tokenType] 
@BuiltValue()
abstract class TokenPairResponse implements Built<TokenPairResponse, TokenPairResponseBuilder> {
  @BuiltValueField(wireName: r'access_token')
  String get accessToken;

  @BuiltValueField(wireName: r'expires_in_seconds')
  int get expiresInSeconds;

  @BuiltValueField(wireName: r'is_new_user')
  bool? get isNewUser;

  @BuiltValueField(wireName: r'refresh_token')
  String get refreshToken;

  @BuiltValueField(wireName: r'token_type')
  TokenPairResponseTokenTypeEnum? get tokenType;
  // enum tokenTypeEnum {  bearer,  };

  TokenPairResponse._();

  factory TokenPairResponse([void updates(TokenPairResponseBuilder b)]) = _$TokenPairResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(TokenPairResponseBuilder b) => b
      ..isNewUser = false
      ..tokenType = TokenPairResponseTokenTypeEnum.valueOf('bearer');

  @BuiltValueSerializer(custom: true)
  static Serializer<TokenPairResponse> get serializer => _$TokenPairResponseSerializer();
}

class _$TokenPairResponseSerializer implements PrimitiveSerializer<TokenPairResponse> {
  @override
  final Iterable<Type> types = const [TokenPairResponse, _$TokenPairResponse];

  @override
  final String wireName = r'TokenPairResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    TokenPairResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'access_token';
    yield serializers.serialize(
      object.accessToken,
      specifiedType: const FullType(String),
    );
    yield r'expires_in_seconds';
    yield serializers.serialize(
      object.expiresInSeconds,
      specifiedType: const FullType(int),
    );
    if (object.isNewUser != null) {
      yield r'is_new_user';
      yield serializers.serialize(
        object.isNewUser,
        specifiedType: const FullType(bool),
      );
    }
    yield r'refresh_token';
    yield serializers.serialize(
      object.refreshToken,
      specifiedType: const FullType(String),
    );
    if (object.tokenType != null) {
      yield r'token_type';
      yield serializers.serialize(
        object.tokenType,
        specifiedType: const FullType(TokenPairResponseTokenTypeEnum),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    TokenPairResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required TokenPairResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'access_token':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.accessToken = valueDes;
          break;
        case r'expires_in_seconds':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.expiresInSeconds = valueDes;
          break;
        case r'is_new_user':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.isNewUser = valueDes;
          break;
        case r'refresh_token':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.refreshToken = valueDes;
          break;
        case r'token_type':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(TokenPairResponseTokenTypeEnum),
          ) as TokenPairResponseTokenTypeEnum?;
          if (valueDes == null) continue;
          result.tokenType = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  TokenPairResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = TokenPairResponseBuilder();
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


class TokenPairResponseTokenTypeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'bearer')
  static const TokenPairResponseTokenTypeEnum bearer = _$tokenPairResponseTokenTypeEnum_bearer;

  static Serializer<TokenPairResponseTokenTypeEnum> get serializer => _$tokenPairResponseTokenTypeEnumSerializer;

  const TokenPairResponseTokenTypeEnum._(String name): super(name);

  static BuiltSet<TokenPairResponseTokenTypeEnum> get values => _$tokenPairResponseTokenTypeEnumValues;
  static TokenPairResponseTokenTypeEnum valueOf(String name) => _$tokenPairResponseTokenTypeEnumValueOf(name);
}

