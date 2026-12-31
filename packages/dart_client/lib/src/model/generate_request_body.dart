//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:reelvani_api/src/model/generate_options.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'generate_request_body.g.dart';

/// GenerateRequestBody
///
/// Properties:
/// * [idempotencyKey] 
/// * [options] 
@BuiltValue()
abstract class GenerateRequestBody implements Built<GenerateRequestBody, GenerateRequestBodyBuilder> {
  @BuiltValueField(wireName: r'idempotency_key')
  String get idempotencyKey;

  @BuiltValueField(wireName: r'options')
  GenerateOptions? get options;

  GenerateRequestBody._();

  factory GenerateRequestBody([void updates(GenerateRequestBodyBuilder b)]) = _$GenerateRequestBody;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(GenerateRequestBodyBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<GenerateRequestBody> get serializer => _$GenerateRequestBodySerializer();
}

class _$GenerateRequestBodySerializer implements PrimitiveSerializer<GenerateRequestBody> {
  @override
  final Iterable<Type> types = const [GenerateRequestBody, _$GenerateRequestBody];

  @override
  final String wireName = r'GenerateRequestBody';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    GenerateRequestBody object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'idempotency_key';
    yield serializers.serialize(
      object.idempotencyKey,
      specifiedType: const FullType(String),
    );
    if (object.options != null) {
      yield r'options';
      yield serializers.serialize(
        object.options,
        specifiedType: const FullType(GenerateOptions),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    GenerateRequestBody object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required GenerateRequestBodyBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'idempotency_key':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.idempotencyKey = valueDes;
          break;
        case r'options':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(GenerateOptions),
          ) as GenerateOptions?;
          if (valueDes == null) continue;
          result.options.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  GenerateRequestBody deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = GenerateRequestBodyBuilder();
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


