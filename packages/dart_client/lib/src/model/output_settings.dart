//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'output_settings.g.dart';

/// OutputSettings
///
/// Properties:
/// * [aspectRatio] 
/// * [fps] 
/// * [height] 
/// * [watermarkFree] 
/// * [width] 
@BuiltValue()
abstract class OutputSettings implements Built<OutputSettings, OutputSettingsBuilder> {
  @BuiltValueField(wireName: r'aspect_ratio')
  OutputSettingsAspectRatioEnum? get aspectRatio;
  // enum aspectRatioEnum {  9:16,  1:1,  };

  @BuiltValueField(wireName: r'fps')
  OutputSettingsFpsEnum? get fps;
  // enum fpsEnum {  24,  30,  60,  };

  @BuiltValueField(wireName: r'height')
  int? get height;

  @BuiltValueField(wireName: r'watermark_free')
  bool? get watermarkFree;

  @BuiltValueField(wireName: r'width')
  int? get width;

  OutputSettings._();

  factory OutputSettings([void updates(OutputSettingsBuilder b)]) = _$OutputSettings;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(OutputSettingsBuilder b) => b
      ..aspectRatio = OutputSettingsAspectRatioEnum.valueOf('9:16')
      ..fps = OutputSettingsFpsEnum.valueOf(OutputSettingsFpsEnum.number30)
      ..height = 1920
      ..watermarkFree = false
      ..width = 1080;

  @BuiltValueSerializer(custom: true)
  static Serializer<OutputSettings> get serializer => _$OutputSettingsSerializer();
}

class _$OutputSettingsSerializer implements PrimitiveSerializer<OutputSettings> {
  @override
  final Iterable<Type> types = const [OutputSettings, _$OutputSettings];

  @override
  final String wireName = r'OutputSettings';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    OutputSettings object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.aspectRatio != null) {
      yield r'aspect_ratio';
      yield serializers.serialize(
        object.aspectRatio,
        specifiedType: const FullType(OutputSettingsAspectRatioEnum),
      );
    }
    if (object.fps != null) {
      yield r'fps';
      yield serializers.serialize(
        object.fps,
        specifiedType: const FullType(OutputSettingsFpsEnum),
      );
    }
    if (object.height != null) {
      yield r'height';
      yield serializers.serialize(
        object.height,
        specifiedType: const FullType(int),
      );
    }
    if (object.watermarkFree != null) {
      yield r'watermark_free';
      yield serializers.serialize(
        object.watermarkFree,
        specifiedType: const FullType(bool),
      );
    }
    if (object.width != null) {
      yield r'width';
      yield serializers.serialize(
        object.width,
        specifiedType: const FullType(int),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    OutputSettings object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required OutputSettingsBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'aspect_ratio':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(OutputSettingsAspectRatioEnum),
          ) as OutputSettingsAspectRatioEnum?;
          if (valueDes == null) continue;
          result.aspectRatio = valueDes;
          break;
        case r'fps':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(OutputSettingsFpsEnum),
          ) as OutputSettingsFpsEnum?;
          if (valueDes == null) continue;
          result.fps = valueDes;
          break;
        case r'height':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.height = valueDes;
          break;
        case r'watermark_free':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.watermarkFree = valueDes;
          break;
        case r'width':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.width = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  OutputSettings deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = OutputSettingsBuilder();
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


class OutputSettingsAspectRatioEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'9:16')
  static const OutputSettingsAspectRatioEnum n9colon16 = _$outputSettingsAspectRatioEnum_n9colon16;
  @BuiltValueEnumConst(wireName: r'1:1')
  static const OutputSettingsAspectRatioEnum n1colon1 = _$outputSettingsAspectRatioEnum_n1colon1;

  static Serializer<OutputSettingsAspectRatioEnum> get serializer => _$outputSettingsAspectRatioEnumSerializer;

  const OutputSettingsAspectRatioEnum._(String name): super(name);

  static BuiltSet<OutputSettingsAspectRatioEnum> get values => _$outputSettingsAspectRatioEnumValues;
  static OutputSettingsAspectRatioEnum valueOf(String name) => _$outputSettingsAspectRatioEnumValueOf(name);
}

class OutputSettingsFpsEnum extends EnumClass {

  @BuiltValueEnumConst(wireNumber: 24)
  static const OutputSettingsFpsEnum number24 = _$outputSettingsFpsEnum_number24;
  @BuiltValueEnumConst(wireNumber: 30)
  static const OutputSettingsFpsEnum number30 = _$outputSettingsFpsEnum_number30;
  @BuiltValueEnumConst(wireNumber: 60)
  static const OutputSettingsFpsEnum number60 = _$outputSettingsFpsEnum_number60;

  static Serializer<OutputSettingsFpsEnum> get serializer => _$outputSettingsFpsEnumSerializer;

  const OutputSettingsFpsEnum._(String name): super(name);

  static BuiltSet<OutputSettingsFpsEnum> get values => _$outputSettingsFpsEnumValues;
  static OutputSettingsFpsEnum valueOf(String name) => _$outputSettingsFpsEnumValueOf(name);
}

