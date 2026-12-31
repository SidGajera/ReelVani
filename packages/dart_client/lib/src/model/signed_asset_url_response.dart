//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'signed_asset_url_response.g.dart';

/// SignedAssetUrlResponse
///
/// Properties:
/// * [assetId] 
/// * [cacheControl] 
/// * [expiresInSeconds] 
/// * [url] 
@BuiltValue()
abstract class SignedAssetUrlResponse implements Built<SignedAssetUrlResponse, SignedAssetUrlResponseBuilder> {
  @BuiltValueField(wireName: r'asset_id')
  String get assetId;

  @BuiltValueField(wireName: r'cache_control')
  String get cacheControl;

  @BuiltValueField(wireName: r'expires_in_seconds')
  int get expiresInSeconds;

  @BuiltValueField(wireName: r'url')
  String get url;

  SignedAssetUrlResponse._();

  factory SignedAssetUrlResponse([void updates(SignedAssetUrlResponseBuilder b)]) = _$SignedAssetUrlResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SignedAssetUrlResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SignedAssetUrlResponse> get serializer => _$SignedAssetUrlResponseSerializer();
}

class _$SignedAssetUrlResponseSerializer implements PrimitiveSerializer<SignedAssetUrlResponse> {
  @override
  final Iterable<Type> types = const [SignedAssetUrlResponse, _$SignedAssetUrlResponse];

  @override
  final String wireName = r'SignedAssetUrlResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SignedAssetUrlResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'asset_id';
    yield serializers.serialize(
      object.assetId,
      specifiedType: const FullType(String),
    );
    yield r'cache_control';
    yield serializers.serialize(
      object.cacheControl,
      specifiedType: const FullType(String),
    );
    yield r'expires_in_seconds';
    yield serializers.serialize(
      object.expiresInSeconds,
      specifiedType: const FullType(int),
    );
    yield r'url';
    yield serializers.serialize(
      object.url,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    SignedAssetUrlResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SignedAssetUrlResponseBuilder result,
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
        case r'cache_control':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.cacheControl = valueDes;
          break;
        case r'expires_in_seconds':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.expiresInSeconds = valueDes;
          break;
        case r'url':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.url = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SignedAssetUrlResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SignedAssetUrlResponseBuilder();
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


