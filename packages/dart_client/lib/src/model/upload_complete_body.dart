//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:reelvani_api/src/model/completed_part_input.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'upload_complete_body.g.dart';

/// UploadCompleteBody
///
/// Properties:
/// * [durationMs] 
/// * [height] 
/// * [parts] 
/// * [uploadId] 
/// * [width] 
@BuiltValue()
abstract class UploadCompleteBody implements Built<UploadCompleteBody, UploadCompleteBodyBuilder> {
  @BuiltValueField(wireName: r'duration_ms')
  int? get durationMs;

  @BuiltValueField(wireName: r'height')
  int? get height;

  @BuiltValueField(wireName: r'parts')
  BuiltList<CompletedPartInput> get parts;

  @BuiltValueField(wireName: r'upload_id')
  String get uploadId;

  @BuiltValueField(wireName: r'width')
  int? get width;

  UploadCompleteBody._();

  factory UploadCompleteBody([void updates(UploadCompleteBodyBuilder b)]) = _$UploadCompleteBody;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(UploadCompleteBodyBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<UploadCompleteBody> get serializer => _$UploadCompleteBodySerializer();
}

class _$UploadCompleteBodySerializer implements PrimitiveSerializer<UploadCompleteBody> {
  @override
  final Iterable<Type> types = const [UploadCompleteBody, _$UploadCompleteBody];

  @override
  final String wireName = r'UploadCompleteBody';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    UploadCompleteBody object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.durationMs != null) {
      yield r'duration_ms';
      yield serializers.serialize(
        object.durationMs,
        specifiedType: const FullType.nullable(int),
      );
    }
    if (object.height != null) {
      yield r'height';
      yield serializers.serialize(
        object.height,
        specifiedType: const FullType.nullable(int),
      );
    }
    yield r'parts';
    yield serializers.serialize(
      object.parts,
      specifiedType: const FullType(BuiltList, [FullType(CompletedPartInput)]),
    );
    yield r'upload_id';
    yield serializers.serialize(
      object.uploadId,
      specifiedType: const FullType(String),
    );
    if (object.width != null) {
      yield r'width';
      yield serializers.serialize(
        object.width,
        specifiedType: const FullType.nullable(int),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    UploadCompleteBody object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required UploadCompleteBodyBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'duration_ms':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.durationMs = valueDes;
          break;
        case r'height':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.height = valueDes;
          break;
        case r'parts':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(CompletedPartInput)]),
          ) as BuiltList<CompletedPartInput>;
          result.parts.replace(valueDes);
          break;
        case r'upload_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.uploadId = valueDes;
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
  UploadCompleteBody deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = UploadCompleteBodyBuilder();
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


