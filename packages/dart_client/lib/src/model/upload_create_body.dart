//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'upload_create_body.g.dart';

/// UploadCreateBody
///
/// Properties:
/// * [bytes] 
/// * [durationMs] 
/// * [kind] 
/// * [mime] 
/// * [partSizeBytes] 
/// * [sha256] 
@BuiltValue()
abstract class UploadCreateBody implements Built<UploadCreateBody, UploadCreateBodyBuilder> {
  @BuiltValueField(wireName: r'bytes')
  int get bytes;

  @BuiltValueField(wireName: r'duration_ms')
  int? get durationMs;

  @BuiltValueField(wireName: r'kind')
  UploadCreateBodyKindEnum get kind;
  // enum kindEnum {  source_video,  source_image,  logo,  audio,  thumbnail,  export,  };

  @BuiltValueField(wireName: r'mime')
  String get mime;

  @BuiltValueField(wireName: r'part_size_bytes')
  int? get partSizeBytes;

  @BuiltValueField(wireName: r'sha256')
  String? get sha256;

  UploadCreateBody._();

  factory UploadCreateBody([void updates(UploadCreateBodyBuilder b)]) = _$UploadCreateBody;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(UploadCreateBodyBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<UploadCreateBody> get serializer => _$UploadCreateBodySerializer();
}

class _$UploadCreateBodySerializer implements PrimitiveSerializer<UploadCreateBody> {
  @override
  final Iterable<Type> types = const [UploadCreateBody, _$UploadCreateBody];

  @override
  final String wireName = r'UploadCreateBody';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    UploadCreateBody object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'bytes';
    yield serializers.serialize(
      object.bytes,
      specifiedType: const FullType(int),
    );
    if (object.durationMs != null) {
      yield r'duration_ms';
      yield serializers.serialize(
        object.durationMs,
        specifiedType: const FullType.nullable(int),
      );
    }
    yield r'kind';
    yield serializers.serialize(
      object.kind,
      specifiedType: const FullType(UploadCreateBodyKindEnum),
    );
    yield r'mime';
    yield serializers.serialize(
      object.mime,
      specifiedType: const FullType(String),
    );
    if (object.partSizeBytes != null) {
      yield r'part_size_bytes';
      yield serializers.serialize(
        object.partSizeBytes,
        specifiedType: const FullType.nullable(int),
      );
    }
    if (object.sha256 != null) {
      yield r'sha256';
      yield serializers.serialize(
        object.sha256,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    UploadCreateBody object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required UploadCreateBodyBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'bytes':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.bytes = valueDes;
          break;
        case r'duration_ms':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.durationMs = valueDes;
          break;
        case r'kind':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(UploadCreateBodyKindEnum),
          ) as UploadCreateBodyKindEnum;
          result.kind = valueDes;
          break;
        case r'mime':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.mime = valueDes;
          break;
        case r'part_size_bytes':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.partSizeBytes = valueDes;
          break;
        case r'sha256':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.sha256 = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  UploadCreateBody deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = UploadCreateBodyBuilder();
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


class UploadCreateBodyKindEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'source_video')
  static const UploadCreateBodyKindEnum sourceVideo = _$uploadCreateBodyKindEnum_sourceVideo;
  @BuiltValueEnumConst(wireName: r'source_image')
  static const UploadCreateBodyKindEnum sourceImage = _$uploadCreateBodyKindEnum_sourceImage;
  @BuiltValueEnumConst(wireName: r'logo')
  static const UploadCreateBodyKindEnum logo = _$uploadCreateBodyKindEnum_logo;
  @BuiltValueEnumConst(wireName: r'audio')
  static const UploadCreateBodyKindEnum audio = _$uploadCreateBodyKindEnum_audio;
  @BuiltValueEnumConst(wireName: r'thumbnail')
  static const UploadCreateBodyKindEnum thumbnail = _$uploadCreateBodyKindEnum_thumbnail;
  @BuiltValueEnumConst(wireName: r'export')
  static const UploadCreateBodyKindEnum export_ = _$uploadCreateBodyKindEnum_export_;

  static Serializer<UploadCreateBodyKindEnum> get serializer => _$uploadCreateBodyKindEnumSerializer;

  const UploadCreateBodyKindEnum._(String name): super(name);

  static BuiltSet<UploadCreateBodyKindEnum> get values => _$uploadCreateBodyKindEnumValues;
  static UploadCreateBodyKindEnum valueOf(String name) => _$uploadCreateBodyKindEnumValueOf(name);
}

