//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'tts_response_body.g.dart';

/// TtsResponseBody
///
/// Properties:
/// * [audioStorageKey] 
/// * [durationMs] 
/// * [label] 
/// * [provider] 
@BuiltValue()
abstract class TtsResponseBody implements Built<TtsResponseBody, TtsResponseBodyBuilder> {
  @BuiltValueField(wireName: r'audio_storage_key')
  String get audioStorageKey;

  @BuiltValueField(wireName: r'duration_ms')
  int get durationMs;

  @BuiltValueField(wireName: r'label')
  String get label;

  @BuiltValueField(wireName: r'provider')
  String get provider;

  TtsResponseBody._();

  factory TtsResponseBody([void updates(TtsResponseBodyBuilder b)]) = _$TtsResponseBody;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(TtsResponseBodyBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<TtsResponseBody> get serializer => _$TtsResponseBodySerializer();
}

class _$TtsResponseBodySerializer implements PrimitiveSerializer<TtsResponseBody> {
  @override
  final Iterable<Type> types = const [TtsResponseBody, _$TtsResponseBody];

  @override
  final String wireName = r'TtsResponseBody';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    TtsResponseBody object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'audio_storage_key';
    yield serializers.serialize(
      object.audioStorageKey,
      specifiedType: const FullType(String),
    );
    yield r'duration_ms';
    yield serializers.serialize(
      object.durationMs,
      specifiedType: const FullType(int),
    );
    yield r'label';
    yield serializers.serialize(
      object.label,
      specifiedType: const FullType(String),
    );
    yield r'provider';
    yield serializers.serialize(
      object.provider,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    TtsResponseBody object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required TtsResponseBodyBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'audio_storage_key':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.audioStorageKey = valueDes;
          break;
        case r'duration_ms':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.durationMs = valueDes;
          break;
        case r'label':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.label = valueDes;
          break;
        case r'provider':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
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
  TtsResponseBody deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = TtsResponseBodyBuilder();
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


