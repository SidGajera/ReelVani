//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'generate_options.g.dart';

/// Export options requested by the user. reel_9_16 is always enabled.
///
/// Properties:
/// * [coverWithLogo] 
/// * [englishVersion] 
/// * [hindiVersion] 
/// * [hookVariants] 
/// * [mp3] 
/// * [reel916] 
/// * [square11] 
/// * [srt] 
@BuiltValue()
abstract class GenerateOptions implements Built<GenerateOptions, GenerateOptionsBuilder> {
  @BuiltValueField(wireName: r'cover_with_logo')
  bool? get coverWithLogo;

  @BuiltValueField(wireName: r'english_version')
  bool? get englishVersion;

  @BuiltValueField(wireName: r'hindi_version')
  bool? get hindiVersion;

  @BuiltValueField(wireName: r'hook_variants')
  bool? get hookVariants;

  @BuiltValueField(wireName: r'mp3')
  bool? get mp3;

  @BuiltValueField(wireName: r'reel_9_16')
  GenerateOptionsReel916Enum? get reel916;
  // enum reel916Enum {  true,  };

  @BuiltValueField(wireName: r'square_1_1')
  bool? get square11;

  @BuiltValueField(wireName: r'srt')
  bool? get srt;

  GenerateOptions._();

  factory GenerateOptions([void updates(GenerateOptionsBuilder b)]) = _$GenerateOptions;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(GenerateOptionsBuilder b) => b
      ..coverWithLogo = false
      ..englishVersion = false
      ..hindiVersion = false
      ..hookVariants = false
      ..mp3 = false
      ..reel916 = GenerateOptionsReel916Enum.valueOf(true)
      ..square11 = false
      ..srt = false;

  @BuiltValueSerializer(custom: true)
  static Serializer<GenerateOptions> get serializer => _$GenerateOptionsSerializer();
}

class _$GenerateOptionsSerializer implements PrimitiveSerializer<GenerateOptions> {
  @override
  final Iterable<Type> types = const [GenerateOptions, _$GenerateOptions];

  @override
  final String wireName = r'GenerateOptions';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    GenerateOptions object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.coverWithLogo != null) {
      yield r'cover_with_logo';
      yield serializers.serialize(
        object.coverWithLogo,
        specifiedType: const FullType(bool),
      );
    }
    if (object.englishVersion != null) {
      yield r'english_version';
      yield serializers.serialize(
        object.englishVersion,
        specifiedType: const FullType(bool),
      );
    }
    if (object.hindiVersion != null) {
      yield r'hindi_version';
      yield serializers.serialize(
        object.hindiVersion,
        specifiedType: const FullType(bool),
      );
    }
    if (object.hookVariants != null) {
      yield r'hook_variants';
      yield serializers.serialize(
        object.hookVariants,
        specifiedType: const FullType(bool),
      );
    }
    if (object.mp3 != null) {
      yield r'mp3';
      yield serializers.serialize(
        object.mp3,
        specifiedType: const FullType(bool),
      );
    }
    if (object.reel916 != null) {
      yield r'reel_9_16';
      yield serializers.serialize(
        object.reel916,
        specifiedType: const FullType(GenerateOptionsReel916Enum),
      );
    }
    if (object.square11 != null) {
      yield r'square_1_1';
      yield serializers.serialize(
        object.square11,
        specifiedType: const FullType(bool),
      );
    }
    if (object.srt != null) {
      yield r'srt';
      yield serializers.serialize(
        object.srt,
        specifiedType: const FullType(bool),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    GenerateOptions object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required GenerateOptionsBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'cover_with_logo':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.coverWithLogo = valueDes;
          break;
        case r'english_version':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.englishVersion = valueDes;
          break;
        case r'hindi_version':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.hindiVersion = valueDes;
          break;
        case r'hook_variants':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.hookVariants = valueDes;
          break;
        case r'mp3':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.mp3 = valueDes;
          break;
        case r'reel_9_16':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(GenerateOptionsReel916Enum),
          ) as GenerateOptionsReel916Enum?;
          if (valueDes == null) continue;
          result.reel916 = valueDes;
          break;
        case r'square_1_1':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.square11 = valueDes;
          break;
        case r'srt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.srt = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  GenerateOptions deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = GenerateOptionsBuilder();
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


class GenerateOptionsReel916Enum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'true')
  static const GenerateOptionsReel916Enum true_ = _$generateOptionsReel916Enum_true_;

  static Serializer<GenerateOptionsReel916Enum> get serializer => _$generateOptionsReel916EnumSerializer;

  const GenerateOptionsReel916Enum._(String name): super(name);

  static BuiltSet<GenerateOptionsReel916Enum> get values => _$generateOptionsReel916EnumValues;
  static GenerateOptionsReel916Enum valueOf(String name) => _$generateOptionsReel916EnumValueOf(name);
}

