//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'analyze_request_body.g.dart';

/// AnalyzeRequestBody
///
/// Properties:
/// * [includeHookCheck] 
/// * [language] 
@BuiltValue()
abstract class AnalyzeRequestBody implements Built<AnalyzeRequestBody, AnalyzeRequestBodyBuilder> {
  @BuiltValueField(wireName: r'include_hook_check')
  bool? get includeHookCheck;

  @BuiltValueField(wireName: r'language')
  AnalyzeRequestBodyLanguageEnum? get language;
  // enum languageEnum {  gu,  hi,  mr,  en,  };

  AnalyzeRequestBody._();

  factory AnalyzeRequestBody([void updates(AnalyzeRequestBodyBuilder b)]) = _$AnalyzeRequestBody;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AnalyzeRequestBodyBuilder b) => b
      ..includeHookCheck = true
      ..language = AnalyzeRequestBodyLanguageEnum.valueOf('gu');

  @BuiltValueSerializer(custom: true)
  static Serializer<AnalyzeRequestBody> get serializer => _$AnalyzeRequestBodySerializer();
}

class _$AnalyzeRequestBodySerializer implements PrimitiveSerializer<AnalyzeRequestBody> {
  @override
  final Iterable<Type> types = const [AnalyzeRequestBody, _$AnalyzeRequestBody];

  @override
  final String wireName = r'AnalyzeRequestBody';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AnalyzeRequestBody object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.includeHookCheck != null) {
      yield r'include_hook_check';
      yield serializers.serialize(
        object.includeHookCheck,
        specifiedType: const FullType(bool),
      );
    }
    if (object.language != null) {
      yield r'language';
      yield serializers.serialize(
        object.language,
        specifiedType: const FullType(AnalyzeRequestBodyLanguageEnum),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    AnalyzeRequestBody object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AnalyzeRequestBodyBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'include_hook_check':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.includeHookCheck = valueDes;
          break;
        case r'language':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(AnalyzeRequestBodyLanguageEnum),
          ) as AnalyzeRequestBodyLanguageEnum?;
          if (valueDes == null) continue;
          result.language = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AnalyzeRequestBody deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AnalyzeRequestBodyBuilder();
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


class AnalyzeRequestBodyLanguageEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'gu')
  static const AnalyzeRequestBodyLanguageEnum gu = _$analyzeRequestBodyLanguageEnum_gu;
  @BuiltValueEnumConst(wireName: r'hi')
  static const AnalyzeRequestBodyLanguageEnum hi = _$analyzeRequestBodyLanguageEnum_hi;
  @BuiltValueEnumConst(wireName: r'mr')
  static const AnalyzeRequestBodyLanguageEnum mr = _$analyzeRequestBodyLanguageEnum_mr;
  @BuiltValueEnumConst(wireName: r'en')
  static const AnalyzeRequestBodyLanguageEnum en = _$analyzeRequestBodyLanguageEnum_en;

  static Serializer<AnalyzeRequestBodyLanguageEnum> get serializer => _$analyzeRequestBodyLanguageEnumSerializer;

  const AnalyzeRequestBodyLanguageEnum._(String name): super(name);

  static BuiltSet<AnalyzeRequestBodyLanguageEnum> get values => _$analyzeRequestBodyLanguageEnumValues;
  static AnalyzeRequestBodyLanguageEnum valueOf(String name) => _$analyzeRequestBodyLanguageEnumValueOf(name);
}

