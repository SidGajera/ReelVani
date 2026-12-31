//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'logo_upload_contract_response.g.dart';

/// LogoUploadContractResponse
///
/// Properties:
/// * [assetId] 
/// * [brandTintHex] 
/// * [expiresInSeconds] 
/// * [uploadUrl] 
@BuiltValue()
abstract class LogoUploadContractResponse implements Built<LogoUploadContractResponse, LogoUploadContractResponseBuilder> {
  @BuiltValueField(wireName: r'asset_id')
  String get assetId;

  @BuiltValueField(wireName: r'brand_tint_hex')
  String get brandTintHex;

  @BuiltValueField(wireName: r'expires_in_seconds')
  int get expiresInSeconds;

  @BuiltValueField(wireName: r'upload_url')
  String get uploadUrl;

  LogoUploadContractResponse._();

  factory LogoUploadContractResponse([void updates(LogoUploadContractResponseBuilder b)]) = _$LogoUploadContractResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(LogoUploadContractResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<LogoUploadContractResponse> get serializer => _$LogoUploadContractResponseSerializer();
}

class _$LogoUploadContractResponseSerializer implements PrimitiveSerializer<LogoUploadContractResponse> {
  @override
  final Iterable<Type> types = const [LogoUploadContractResponse, _$LogoUploadContractResponse];

  @override
  final String wireName = r'LogoUploadContractResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    LogoUploadContractResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'asset_id';
    yield serializers.serialize(
      object.assetId,
      specifiedType: const FullType(String),
    );
    yield r'brand_tint_hex';
    yield serializers.serialize(
      object.brandTintHex,
      specifiedType: const FullType(String),
    );
    yield r'expires_in_seconds';
    yield serializers.serialize(
      object.expiresInSeconds,
      specifiedType: const FullType(int),
    );
    yield r'upload_url';
    yield serializers.serialize(
      object.uploadUrl,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    LogoUploadContractResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required LogoUploadContractResponseBuilder result,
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
        case r'brand_tint_hex':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.brandTintHex = valueDes;
          break;
        case r'expires_in_seconds':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.expiresInSeconds = valueDes;
          break;
        case r'upload_url':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.uploadUrl = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  LogoUploadContractResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = LogoUploadContractResponseBuilder();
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


