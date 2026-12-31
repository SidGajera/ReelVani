//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:reelvani_api/src/model/presigned_part_schema.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'upload_create_response.g.dart';

/// UploadCreateResponse
///
/// Properties:
/// * [assetId] 
/// * [expiresInSeconds] 
/// * [partSizeBytes] 
/// * [parts] 
/// * [storageKey] 
/// * [uploadId] 
@BuiltValue()
abstract class UploadCreateResponse implements Built<UploadCreateResponse, UploadCreateResponseBuilder> {
  @BuiltValueField(wireName: r'asset_id')
  String get assetId;

  @BuiltValueField(wireName: r'expires_in_seconds')
  int get expiresInSeconds;

  @BuiltValueField(wireName: r'part_size_bytes')
  int get partSizeBytes;

  @BuiltValueField(wireName: r'parts')
  BuiltList<PresignedPartSchema> get parts;

  @BuiltValueField(wireName: r'storage_key')
  String get storageKey;

  @BuiltValueField(wireName: r'upload_id')
  String get uploadId;

  UploadCreateResponse._();

  factory UploadCreateResponse([void updates(UploadCreateResponseBuilder b)]) = _$UploadCreateResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(UploadCreateResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<UploadCreateResponse> get serializer => _$UploadCreateResponseSerializer();
}

class _$UploadCreateResponseSerializer implements PrimitiveSerializer<UploadCreateResponse> {
  @override
  final Iterable<Type> types = const [UploadCreateResponse, _$UploadCreateResponse];

  @override
  final String wireName = r'UploadCreateResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    UploadCreateResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'asset_id';
    yield serializers.serialize(
      object.assetId,
      specifiedType: const FullType(String),
    );
    yield r'expires_in_seconds';
    yield serializers.serialize(
      object.expiresInSeconds,
      specifiedType: const FullType(int),
    );
    yield r'part_size_bytes';
    yield serializers.serialize(
      object.partSizeBytes,
      specifiedType: const FullType(int),
    );
    yield r'parts';
    yield serializers.serialize(
      object.parts,
      specifiedType: const FullType(BuiltList, [FullType(PresignedPartSchema)]),
    );
    yield r'storage_key';
    yield serializers.serialize(
      object.storageKey,
      specifiedType: const FullType(String),
    );
    yield r'upload_id';
    yield serializers.serialize(
      object.uploadId,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    UploadCreateResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required UploadCreateResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'asset_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.assetId = valueDes;
          break;
        case r'expires_in_seconds':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.expiresInSeconds = valueDes;
          break;
        case r'part_size_bytes':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.partSizeBytes = valueDes;
          break;
        case r'parts':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(PresignedPartSchema)]),
          ) as BuiltList<PresignedPartSchema>;
          result.parts.replace(valueDes);
          break;
        case r'storage_key':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.storageKey = valueDes;
          break;
        case r'upload_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.uploadId = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  UploadCreateResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = UploadCreateResponseBuilder();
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


