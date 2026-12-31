//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'upload_complete_response.g.dart';

/// UploadCompleteResponse
///
/// Properties:
/// * [assetId] 
/// * [status] 
/// * [verificationQueued] 
@BuiltValue()
abstract class UploadCompleteResponse implements Built<UploadCompleteResponse, UploadCompleteResponseBuilder> {
  @BuiltValueField(wireName: r'asset_id')
  String get assetId;

  @BuiltValueField(wireName: r'status')
  UploadCompleteResponseStatusEnum get status;
  // enum statusEnum {  uploading,  ready,  rejected,  };

  @BuiltValueField(wireName: r'verification_queued')
  bool? get verificationQueued;

  UploadCompleteResponse._();

  factory UploadCompleteResponse([void updates(UploadCompleteResponseBuilder b)]) = _$UploadCompleteResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(UploadCompleteResponseBuilder b) => b
      ..verificationQueued = true;

  @BuiltValueSerializer(custom: true)
  static Serializer<UploadCompleteResponse> get serializer => _$UploadCompleteResponseSerializer();
}

class _$UploadCompleteResponseSerializer implements PrimitiveSerializer<UploadCompleteResponse> {
  @override
  final Iterable<Type> types = const [UploadCompleteResponse, _$UploadCompleteResponse];

  @override
  final String wireName = r'UploadCompleteResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    UploadCompleteResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'asset_id';
    yield serializers.serialize(
      object.assetId,
      specifiedType: const FullType(String),
    );
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(UploadCompleteResponseStatusEnum),
    );
    if (object.verificationQueued != null) {
      yield r'verification_queued';
      yield serializers.serialize(
        object.verificationQueued,
        specifiedType: const FullType(bool),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    UploadCompleteResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required UploadCompleteResponseBuilder result,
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
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(UploadCompleteResponseStatusEnum),
          ) as UploadCompleteResponseStatusEnum;
          result.status = valueDes;
          break;
        case r'verification_queued':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.verificationQueued = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  UploadCompleteResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = UploadCompleteResponseBuilder();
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


class UploadCompleteResponseStatusEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'uploading')
  static const UploadCompleteResponseStatusEnum uploading = _$uploadCompleteResponseStatusEnum_uploading;
  @BuiltValueEnumConst(wireName: r'ready')
  static const UploadCompleteResponseStatusEnum ready = _$uploadCompleteResponseStatusEnum_ready;
  @BuiltValueEnumConst(wireName: r'rejected')
  static const UploadCompleteResponseStatusEnum rejected = _$uploadCompleteResponseStatusEnum_rejected;

  static Serializer<UploadCompleteResponseStatusEnum> get serializer => _$uploadCompleteResponseStatusEnumSerializer;

  const UploadCompleteResponseStatusEnum._(String name): super(name);

  static BuiltSet<UploadCompleteResponseStatusEnum> get values => _$uploadCompleteResponseStatusEnumValues;
  static UploadCompleteResponseStatusEnum valueOf(String name) => _$uploadCompleteResponseStatusEnumValueOf(name);
}

