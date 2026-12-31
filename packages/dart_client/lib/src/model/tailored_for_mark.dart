//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'tailored_for_mark.g.dart';

/// TailoredForMark
///
/// Properties:
/// * [enabled] 
/// * [previewOnly] 
/// * [text] 
@BuiltValue()
abstract class TailoredForMark implements Built<TailoredForMark, TailoredForMarkBuilder> {
  @BuiltValueField(wireName: r'enabled')
  bool? get enabled;

  @BuiltValueField(wireName: r'preview_only')
  TailoredForMarkPreviewOnlyEnum? get previewOnly;
  // enum previewOnlyEnum {  true,  };

  @BuiltValueField(wireName: r'text')
  String? get text;

  TailoredForMark._();

  factory TailoredForMark([void updates(TailoredForMarkBuilder b)]) = _$TailoredForMark;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(TailoredForMarkBuilder b) => b
      ..enabled = true
      ..previewOnly = TailoredForMarkPreviewOnlyEnum.valueOf(true)
      ..text = 'Tailored for Your Studio';

  @BuiltValueSerializer(custom: true)
  static Serializer<TailoredForMark> get serializer => _$TailoredForMarkSerializer();
}

class _$TailoredForMarkSerializer implements PrimitiveSerializer<TailoredForMark> {
  @override
  final Iterable<Type> types = const [TailoredForMark, _$TailoredForMark];

  @override
  final String wireName = r'TailoredForMark';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    TailoredForMark object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.enabled != null) {
      yield r'enabled';
      yield serializers.serialize(
        object.enabled,
        specifiedType: const FullType(bool),
      );
    }
    if (object.previewOnly != null) {
      yield r'preview_only';
      yield serializers.serialize(
        object.previewOnly,
        specifiedType: const FullType(TailoredForMarkPreviewOnlyEnum),
      );
    }
    if (object.text != null) {
      yield r'text';
      yield serializers.serialize(
        object.text,
        specifiedType: const FullType(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    TailoredForMark object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required TailoredForMarkBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'enabled':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.enabled = valueDes;
          break;
        case r'preview_only':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(TailoredForMarkPreviewOnlyEnum),
          ) as TailoredForMarkPreviewOnlyEnum?;
          if (valueDes == null) continue;
          result.previewOnly = valueDes;
          break;
        case r'text':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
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
  TailoredForMark deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = TailoredForMarkBuilder();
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


class TailoredForMarkPreviewOnlyEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'true')
  static const TailoredForMarkPreviewOnlyEnum true_ = _$tailoredForMarkPreviewOnlyEnum_true_;

  static Serializer<TailoredForMarkPreviewOnlyEnum> get serializer => _$tailoredForMarkPreviewOnlyEnumSerializer;

  const TailoredForMarkPreviewOnlyEnum._(String name): super(name);

  static BuiltSet<TailoredForMarkPreviewOnlyEnum> get values => _$tailoredForMarkPreviewOnlyEnumValues;
  static TailoredForMarkPreviewOnlyEnum valueOf(String name) => _$tailoredForMarkPreviewOnlyEnumValueOf(name);
}

