//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'caption_word.g.dart';

/// CaptionWord
///
/// Properties:
/// * [endMs] 
/// * [startMs] 
/// * [text] 
@BuiltValue()
abstract class CaptionWord implements Built<CaptionWord, CaptionWordBuilder> {
  @BuiltValueField(wireName: r'end_ms')
  int get endMs;

  @BuiltValueField(wireName: r'start_ms')
  int get startMs;

  @BuiltValueField(wireName: r'text')
  String get text;

  CaptionWord._();

  factory CaptionWord([void updates(CaptionWordBuilder b)]) = _$CaptionWord;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CaptionWordBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CaptionWord> get serializer => _$CaptionWordSerializer();
}

class _$CaptionWordSerializer implements PrimitiveSerializer<CaptionWord> {
  @override
  final Iterable<Type> types = const [CaptionWord, _$CaptionWord];

  @override
  final String wireName = r'CaptionWord';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CaptionWord object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'end_ms';
    yield serializers.serialize(
      object.endMs,
      specifiedType: const FullType(int),
    );
    yield r'start_ms';
    yield serializers.serialize(
      object.startMs,
      specifiedType: const FullType(int),
    );
    yield r'text';
    yield serializers.serialize(
      object.text,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    CaptionWord object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required CaptionWordBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'end_ms':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.endMs = valueDes;
          break;
        case r'start_ms':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.startMs = valueDes;
          break;
        case r'text':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.text = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  CaptionWord deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CaptionWordBuilder();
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


