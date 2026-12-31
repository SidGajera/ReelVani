//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'business_export_response.g.dart';

/// BusinessExportResponse
///
/// Properties:
/// * [businessId] 
/// * [downloadUrl] 
/// * [expiresInSeconds] 
/// * [exportId] 
/// * [reassurance] 
/// * [state] 
/// * [storageKey] 
@BuiltValue()
abstract class BusinessExportResponse implements Built<BusinessExportResponse, BusinessExportResponseBuilder> {
  @BuiltValueField(wireName: r'business_id')
  String get businessId;

  @BuiltValueField(wireName: r'download_url')
  String get downloadUrl;

  @BuiltValueField(wireName: r'expires_in_seconds')
  int get expiresInSeconds;

  @BuiltValueField(wireName: r'export_id')
  String get exportId;

  @BuiltValueField(wireName: r'reassurance')
  String? get reassurance;

  @BuiltValueField(wireName: r'state')
  String get state;

  @BuiltValueField(wireName: r'storage_key')
  String get storageKey;

  BusinessExportResponse._();

  factory BusinessExportResponse([void updates(BusinessExportResponseBuilder b)]) = _$BusinessExportResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(BusinessExportResponseBuilder b) => b
      ..reassurance = 'Nothing posts without your approval. Easy undo anytime.';

  @BuiltValueSerializer(custom: true)
  static Serializer<BusinessExportResponse> get serializer => _$BusinessExportResponseSerializer();
}

class _$BusinessExportResponseSerializer implements PrimitiveSerializer<BusinessExportResponse> {
  @override
  final Iterable<Type> types = const [BusinessExportResponse, _$BusinessExportResponse];

  @override
  final String wireName = r'BusinessExportResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    BusinessExportResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'business_id';
    yield serializers.serialize(
      object.businessId,
      specifiedType: const FullType(String),
    );
    yield r'download_url';
    yield serializers.serialize(
      object.downloadUrl,
      specifiedType: const FullType(String),
    );
    yield r'expires_in_seconds';
    yield serializers.serialize(
      object.expiresInSeconds,
      specifiedType: const FullType(int),
    );
    yield r'export_id';
    yield serializers.serialize(
      object.exportId,
      specifiedType: const FullType(String),
    );
    if (object.reassurance != null) {
      yield r'reassurance';
      yield serializers.serialize(
        object.reassurance,
        specifiedType: const FullType(String),
      );
    }
    yield r'state';
    yield serializers.serialize(
      object.state,
      specifiedType: const FullType(String),
    );
    yield r'storage_key';
    yield serializers.serialize(
      object.storageKey,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    BusinessExportResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required BusinessExportResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'business_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.businessId = valueDes;
          break;
        case r'download_url':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.downloadUrl = valueDes;
          break;
        case r'expires_in_seconds':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.expiresInSeconds = valueDes;
          break;
        case r'export_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.exportId = valueDes;
          break;
        case r'reassurance':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.reassurance = valueDes;
          break;
        case r'state':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.state = valueDes;
          break;
        case r'storage_key':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.storageKey = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  BusinessExportResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = BusinessExportResponseBuilder();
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


