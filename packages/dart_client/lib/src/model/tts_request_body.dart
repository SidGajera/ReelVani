//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'tts_request_body.g.dart';

/// TtsRequestBody
///
/// Properties:
/// * [language] 
/// * [text] 
/// * [userConfirmedNarration] 
/// * [voiceCloneRequested] 
@BuiltValue()
abstract class TtsRequestBody implements Built<TtsRequestBody, TtsRequestBodyBuilder> {
  @BuiltValueField(wireName: r'language')
  TtsRequestBodyLanguageEnum? get language;
  // enum languageEnum {  gu,  hi,  mr,  en,  };

  @BuiltValueField(wireName: r'text')
  String get text;

  @BuiltValueField(wireName: r'user_confirmed_narration')
  bool? get userConfirmedNarration;

  @BuiltValueField(wireName: r'voice_clone_requested')
  bool? get voiceCloneRequested;

  TtsRequestBody._();

  factory TtsRequestBody([void updates(TtsRequestBodyBuilder b)]) = _$TtsRequestBody;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(TtsRequestBodyBuilder b) => b
      ..language = TtsRequestBodyLanguageEnum.valueOf('gu')
      ..userConfirmedNarration = false
      ..voiceCloneRequested = false;

  @BuiltValueSerializer(custom: true)
  static Serializer<TtsRequestBody> get serializer => _$TtsRequestBodySerializer();
}

class _$TtsRequestBodySerializer implements PrimitiveSerializer<TtsRequestBody> {
  @override
  final Iterable<Type> types = const [TtsRequestBody, _$TtsRequestBody];

  @override
  final String wireName = r'TtsRequestBody';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    TtsRequestBody object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.language != null) {
      yield r'language';
      yield serializers.serialize(
        object.language,
        specifiedType: const FullType(TtsRequestBodyLanguageEnum),
      );
    }
    yield r'text';
    yield serializers.serialize(
      object.text,
      specifiedType: const FullType(String),
    );
    if (object.userConfirmedNarration != null) {
      yield r'user_confirmed_narration';
      yield serializers.serialize(
        object.userConfirmedNarration,
        specifiedType: const FullType(bool),
      );
    }
    if (object.voiceCloneRequested != null) {
      yield r'voice_clone_requested';
      yield serializers.serialize(
        object.voiceCloneRequested,
        specifiedType: const FullType(bool),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    TtsRequestBody object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required TtsRequestBodyBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'language':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(TtsRequestBodyLanguageEnum),
          ) as TtsRequestBodyLanguageEnum?;
          if (valueDes == null) continue;
          result.language = valueDes;
          break;
        case r'text':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.text = valueDes;
          break;
        case r'user_confirmed_narration':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.userConfirmedNarration = valueDes;
          break;
        case r'voice_clone_requested':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.voiceCloneRequested = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  TtsRequestBody deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = TtsRequestBodyBuilder();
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


class TtsRequestBodyLanguageEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'gu')
  static const TtsRequestBodyLanguageEnum gu = _$ttsRequestBodyLanguageEnum_gu;
  @BuiltValueEnumConst(wireName: r'hi')
  static const TtsRequestBodyLanguageEnum hi = _$ttsRequestBodyLanguageEnum_hi;
  @BuiltValueEnumConst(wireName: r'mr')
  static const TtsRequestBodyLanguageEnum mr = _$ttsRequestBodyLanguageEnum_mr;
  @BuiltValueEnumConst(wireName: r'en')
  static const TtsRequestBodyLanguageEnum en = _$ttsRequestBodyLanguageEnum_en;

  static Serializer<TtsRequestBodyLanguageEnum> get serializer => _$ttsRequestBodyLanguageEnumSerializer;

  const TtsRequestBodyLanguageEnum._(String name): super(name);

  static BuiltSet<TtsRequestBodyLanguageEnum> get values => _$ttsRequestBodyLanguageEnumValues;
  static TtsRequestBodyLanguageEnum valueOf(String name) => _$ttsRequestBodyLanguageEnumValueOf(name);
}

