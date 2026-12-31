//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'provider_test_response.g.dart';

/// ProviderTestResponse
///
/// Properties:
/// * [detail] 
/// * [ok] 
/// * [provider] 
@BuiltValue()
abstract class ProviderTestResponse implements Built<ProviderTestResponse, ProviderTestResponseBuilder> {
  @BuiltValueField(wireName: r'detail')
  String get detail;

  @BuiltValueField(wireName: r'ok')
  bool get ok;

  @BuiltValueField(wireName: r'provider')
  ProviderTestResponseProviderEnum get provider;
  // enum providerEnum {  openai,  gemini,  claude,  };

  ProviderTestResponse._();

  factory ProviderTestResponse([void updates(ProviderTestResponseBuilder b)]) = _$ProviderTestResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ProviderTestResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ProviderTestResponse> get serializer => _$ProviderTestResponseSerializer();
}

class _$ProviderTestResponseSerializer implements PrimitiveSerializer<ProviderTestResponse> {
  @override
  final Iterable<Type> types = const [ProviderTestResponse, _$ProviderTestResponse];

  @override
  final String wireName = r'ProviderTestResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ProviderTestResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'detail';
    yield serializers.serialize(
      object.detail,
      specifiedType: const FullType(String),
    );
    yield r'ok';
    yield serializers.serialize(
      object.ok,
      specifiedType: const FullType(bool),
    );
    yield r'provider';
    yield serializers.serialize(
      object.provider,
      specifiedType: const FullType(ProviderTestResponseProviderEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ProviderTestResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ProviderTestResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'detail':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.detail = valueDes;
          break;
        case r'ok':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.ok = valueDes;
          break;
        case r'provider':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ProviderTestResponseProviderEnum),
          ) as ProviderTestResponseProviderEnum;
          result.provider = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ProviderTestResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ProviderTestResponseBuilder();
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


class ProviderTestResponseProviderEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'openai')
  static const ProviderTestResponseProviderEnum openai = _$providerTestResponseProviderEnum_openai;
  @BuiltValueEnumConst(wireName: r'gemini')
  static const ProviderTestResponseProviderEnum gemini = _$providerTestResponseProviderEnum_gemini;
  @BuiltValueEnumConst(wireName: r'claude')
  static const ProviderTestResponseProviderEnum claude = _$providerTestResponseProviderEnum_claude;

  static Serializer<ProviderTestResponseProviderEnum> get serializer => _$providerTestResponseProviderEnumSerializer;

  const ProviderTestResponseProviderEnum._(String name): super(name);

  static BuiltSet<ProviderTestResponseProviderEnum> get values => _$providerTestResponseProviderEnumValues;
  static ProviderTestResponseProviderEnum valueOf(String name) => _$providerTestResponseProviderEnumValueOf(name);
}

