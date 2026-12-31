//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'share_link_response.g.dart';

/// ShareLinkResponse
///
/// Properties:
/// * [assetId] 
/// * [expiresInSeconds] 
/// * [reassurance] 
/// * [shareUrl] 
@BuiltValue()
abstract class ShareLinkResponse implements Built<ShareLinkResponse, ShareLinkResponseBuilder> {
  @BuiltValueField(wireName: r'asset_id')
  String get assetId;

  @BuiltValueField(wireName: r'expires_in_seconds')
  int? get expiresInSeconds;

  @BuiltValueField(wireName: r'reassurance')
  String? get reassurance;

  @BuiltValueField(wireName: r'share_url')
  String get shareUrl;

  ShareLinkResponse._();

  factory ShareLinkResponse([void updates(ShareLinkResponseBuilder b)]) = _$ShareLinkResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ShareLinkResponseBuilder b) => b
      ..expiresInSeconds = 604800
      ..reassurance = 'Nothing posts without your approval. Easy undo anytime.';

  @BuiltValueSerializer(custom: true)
  static Serializer<ShareLinkResponse> get serializer => _$ShareLinkResponseSerializer();
}

class _$ShareLinkResponseSerializer implements PrimitiveSerializer<ShareLinkResponse> {
  @override
  final Iterable<Type> types = const [ShareLinkResponse, _$ShareLinkResponse];

  @override
  final String wireName = r'ShareLinkResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ShareLinkResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'asset_id';
    yield serializers.serialize(
      object.assetId,
      specifiedType: const FullType(String),
    );
    if (object.expiresInSeconds != null) {
      yield r'expires_in_seconds';
      yield serializers.serialize(
        object.expiresInSeconds,
        specifiedType: const FullType(int),
      );
    }
    if (object.reassurance != null) {
      yield r'reassurance';
      yield serializers.serialize(
        object.reassurance,
        specifiedType: const FullType(String),
      );
    }
    yield r'share_url';
    yield serializers.serialize(
      object.shareUrl,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ShareLinkResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ShareLinkResponseBuilder result,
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
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.expiresInSeconds = valueDes;
          break;
        case r'reassurance':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.reassurance = valueDes;
          break;
        case r'share_url':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.shareUrl = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ShareLinkResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ShareLinkResponseBuilder();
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


