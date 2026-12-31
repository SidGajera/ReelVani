//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'music_policy_check_response.g.dart';

/// MusicPolicyCheckResponse
///
/// Properties:
/// * [allowed] 
/// * [code] 
/// * [message] 
/// * [result] 
@BuiltValue()
abstract class MusicPolicyCheckResponse implements Built<MusicPolicyCheckResponse, MusicPolicyCheckResponseBuilder> {
  @BuiltValueField(wireName: r'allowed')
  bool get allowed;

  @BuiltValueField(wireName: r'code')
  String get code;

  @BuiltValueField(wireName: r'message')
  String get message;

  @BuiltValueField(wireName: r'result')
  String get result;

  MusicPolicyCheckResponse._();

  factory MusicPolicyCheckResponse([void updates(MusicPolicyCheckResponseBuilder b)]) = _$MusicPolicyCheckResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MusicPolicyCheckResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<MusicPolicyCheckResponse> get serializer => _$MusicPolicyCheckResponseSerializer();
}

class _$MusicPolicyCheckResponseSerializer implements PrimitiveSerializer<MusicPolicyCheckResponse> {
  @override
  final Iterable<Type> types = const [MusicPolicyCheckResponse, _$MusicPolicyCheckResponse];

  @override
  final String wireName = r'MusicPolicyCheckResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    MusicPolicyCheckResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'allowed';
    yield serializers.serialize(
      object.allowed,
      specifiedType: const FullType(bool),
    );
    yield r'code';
    yield serializers.serialize(
      object.code,
      specifiedType: const FullType(String),
    );
    yield r'message';
    yield serializers.serialize(
      object.message,
      specifiedType: const FullType(String),
    );
    yield r'result';
    yield serializers.serialize(
      object.result,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    MusicPolicyCheckResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required MusicPolicyCheckResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'allowed':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.allowed = valueDes;
          break;
        case r'code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.code = valueDes;
          break;
        case r'message':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.message = valueDes;
          break;
        case r'result':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.result = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  MusicPolicyCheckResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MusicPolicyCheckResponseBuilder();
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


