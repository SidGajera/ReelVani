//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:reelvani_api/src/model/caption_word.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'caption_track.g.dart';

/// CaptionTrack
///
/// Properties:
/// * [highlightHex] 
/// * [language] 
/// * [stylePreset] 
/// * [words] 
@BuiltValue()
abstract class CaptionTrack implements Built<CaptionTrack, CaptionTrackBuilder> {
  @BuiltValueField(wireName: r'highlight_hex')
  String? get highlightHex;

  @BuiltValueField(wireName: r'language')
  CaptionTrackLanguageEnum? get language;
  // enum languageEnum {  gu,  hi,  mr,  en,  };

  @BuiltValueField(wireName: r'style_preset')
  CaptionTrackStylePresetEnum? get stylePreset;
  // enum stylePresetEnum {  clean_bottom,  warm_pill,  crisp_card,  kesar,  };

  @BuiltValueField(wireName: r'words')
  BuiltList<CaptionWord>? get words;

  CaptionTrack._();

  factory CaptionTrack([void updates(CaptionTrackBuilder b)]) = _$CaptionTrack;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CaptionTrackBuilder b) => b
      ..highlightHex = '#059669'
      ..language = CaptionTrackLanguageEnum.valueOf('gu')
      ..stylePreset = CaptionTrackStylePresetEnum.valueOf('clean_bottom');

  @BuiltValueSerializer(custom: true)
  static Serializer<CaptionTrack> get serializer => _$CaptionTrackSerializer();
}

class _$CaptionTrackSerializer implements PrimitiveSerializer<CaptionTrack> {
  @override
  final Iterable<Type> types = const [CaptionTrack, _$CaptionTrack];

  @override
  final String wireName = r'CaptionTrack';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CaptionTrack object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.highlightHex != null) {
      yield r'highlight_hex';
      yield serializers.serialize(
        object.highlightHex,
        specifiedType: const FullType(String),
      );
    }
    if (object.language != null) {
      yield r'language';
      yield serializers.serialize(
        object.language,
        specifiedType: const FullType(CaptionTrackLanguageEnum),
      );
    }
    if (object.stylePreset != null) {
      yield r'style_preset';
      yield serializers.serialize(
        object.stylePreset,
        specifiedType: const FullType(CaptionTrackStylePresetEnum),
      );
    }
    if (object.words != null) {
      yield r'words';
      yield serializers.serialize(
        object.words,
        specifiedType: const FullType(BuiltList, [FullType(CaptionWord)]),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    CaptionTrack object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required CaptionTrackBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'highlight_hex':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.highlightHex = valueDes;
          break;
        case r'language':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(CaptionTrackLanguageEnum),
          ) as CaptionTrackLanguageEnum?;
          if (valueDes == null) continue;
          result.language = valueDes;
          break;
        case r'style_preset':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(CaptionTrackStylePresetEnum),
          ) as CaptionTrackStylePresetEnum?;
          if (valueDes == null) continue;
          result.stylePreset = valueDes;
          break;
        case r'words':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(CaptionWord)]),
          ) as BuiltList<CaptionWord>?;
          if (valueDes == null) continue;
          result.words.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  CaptionTrack deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CaptionTrackBuilder();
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


class CaptionTrackLanguageEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'gu')
  static const CaptionTrackLanguageEnum gu = _$captionTrackLanguageEnum_gu;
  @BuiltValueEnumConst(wireName: r'hi')
  static const CaptionTrackLanguageEnum hi = _$captionTrackLanguageEnum_hi;
  @BuiltValueEnumConst(wireName: r'mr')
  static const CaptionTrackLanguageEnum mr = _$captionTrackLanguageEnum_mr;
  @BuiltValueEnumConst(wireName: r'en')
  static const CaptionTrackLanguageEnum en = _$captionTrackLanguageEnum_en;

  static Serializer<CaptionTrackLanguageEnum> get serializer => _$captionTrackLanguageEnumSerializer;

  const CaptionTrackLanguageEnum._(String name): super(name);

  static BuiltSet<CaptionTrackLanguageEnum> get values => _$captionTrackLanguageEnumValues;
  static CaptionTrackLanguageEnum valueOf(String name) => _$captionTrackLanguageEnumValueOf(name);
}

class CaptionTrackStylePresetEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'clean_bottom')
  static const CaptionTrackStylePresetEnum cleanBottom = _$captionTrackStylePresetEnum_cleanBottom;
  @BuiltValueEnumConst(wireName: r'warm_pill')
  static const CaptionTrackStylePresetEnum warmPill = _$captionTrackStylePresetEnum_warmPill;
  @BuiltValueEnumConst(wireName: r'crisp_card')
  static const CaptionTrackStylePresetEnum crispCard = _$captionTrackStylePresetEnum_crispCard;
  @BuiltValueEnumConst(wireName: r'kesar')
  static const CaptionTrackStylePresetEnum kesar = _$captionTrackStylePresetEnum_kesar;

  static Serializer<CaptionTrackStylePresetEnum> get serializer => _$captionTrackStylePresetEnumSerializer;

  const CaptionTrackStylePresetEnum._(String name): super(name);

  static BuiltSet<CaptionTrackStylePresetEnum> get values => _$captionTrackStylePresetEnumValues;
  static CaptionTrackStylePresetEnum valueOf(String name) => _$captionTrackStylePresetEnumValueOf(name);
}

