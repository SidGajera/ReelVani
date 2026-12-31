//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'asset_list_item.g.dart';

/// AssetListItem
///
/// Properties:
/// * [blurPlaceholder] 
/// * [bytes] 
/// * [createdAt] 
/// * [durationMs] 
/// * [height] 
/// * [id] 
/// * [kind] 
/// * [mime] 
/// * [status] 
/// * [thumbnail320Bytes] 
/// * [thumbnail320Url] 
/// * [width] 
@BuiltValue()
abstract class AssetListItem implements Built<AssetListItem, AssetListItemBuilder> {
  @BuiltValueField(wireName: r'blur_placeholder')
  String? get blurPlaceholder;

  @BuiltValueField(wireName: r'bytes')
  int get bytes;

  @BuiltValueField(wireName: r'created_at')
  DateTime? get createdAt;

  @BuiltValueField(wireName: r'duration_ms')
  int? get durationMs;

  @BuiltValueField(wireName: r'height')
  int? get height;

  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'kind')
  AssetListItemKindEnum get kind;
  // enum kindEnum {  source_video,  source_image,  logo,  audio,  thumbnail,  export,  };

  @BuiltValueField(wireName: r'mime')
  String get mime;

  @BuiltValueField(wireName: r'status')
  AssetListItemStatusEnum get status;
  // enum statusEnum {  uploading,  ready,  rejected,  };

  @BuiltValueField(wireName: r'thumbnail_320_bytes')
  int? get thumbnail320Bytes;

  @BuiltValueField(wireName: r'thumbnail_320_url')
  String? get thumbnail320Url;

  @BuiltValueField(wireName: r'width')
  int? get width;

  AssetListItem._();

  factory AssetListItem([void updates(AssetListItemBuilder b)]) = _$AssetListItem;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AssetListItemBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AssetListItem> get serializer => _$AssetListItemSerializer();
}

class _$AssetListItemSerializer implements PrimitiveSerializer<AssetListItem> {
  @override
  final Iterable<Type> types = const [AssetListItem, _$AssetListItem];

  @override
  final String wireName = r'AssetListItem';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AssetListItem object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.blurPlaceholder != null) {
      yield r'blur_placeholder';
      yield serializers.serialize(
        object.blurPlaceholder,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'bytes';
    yield serializers.serialize(
      object.bytes,
      specifiedType: const FullType(int),
    );
    if (object.createdAt != null) {
      yield r'created_at';
      yield serializers.serialize(
        object.createdAt,
        specifiedType: const FullType.nullable(DateTime),
      );
    }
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
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'kind';
    yield serializers.serialize(
      object.kind,
      specifiedType: const FullType(AssetListItemKindEnum),
    );
    yield r'mime';
    yield serializers.serialize(
      object.mime,
      specifiedType: const FullType(String),
    );
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(AssetListItemStatusEnum),
    );
    if (object.thumbnail320Bytes != null) {
      yield r'thumbnail_320_bytes';
      yield serializers.serialize(
        object.thumbnail320Bytes,
        specifiedType: const FullType.nullable(int),
      );
    }
    if (object.thumbnail320Url != null) {
      yield r'thumbnail_320_url';
      yield serializers.serialize(
        object.thumbnail320Url,
        specifiedType: const FullType.nullable(String),
      );
    }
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
    AssetListItem object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AssetListItemBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'blur_placeholder':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.blurPlaceholder = valueDes;
          break;
        case r'bytes':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.bytes = valueDes;
          break;
        case r'created_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.createdAt = valueDes;
          break;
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
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'kind':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AssetListItemKindEnum),
          ) as AssetListItemKindEnum;
          result.kind = valueDes;
          break;
        case r'mime':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.mime = valueDes;
          break;
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AssetListItemStatusEnum),
          ) as AssetListItemStatusEnum;
          result.status = valueDes;
          break;
        case r'thumbnail_320_bytes':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.thumbnail320Bytes = valueDes;
          break;
        case r'thumbnail_320_url':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.thumbnail320Url = valueDes;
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
  AssetListItem deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AssetListItemBuilder();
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


class AssetListItemKindEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'source_video')
  static const AssetListItemKindEnum sourceVideo = _$assetListItemKindEnum_sourceVideo;
  @BuiltValueEnumConst(wireName: r'source_image')
  static const AssetListItemKindEnum sourceImage = _$assetListItemKindEnum_sourceImage;
  @BuiltValueEnumConst(wireName: r'logo')
  static const AssetListItemKindEnum logo = _$assetListItemKindEnum_logo;
  @BuiltValueEnumConst(wireName: r'audio')
  static const AssetListItemKindEnum audio = _$assetListItemKindEnum_audio;
  @BuiltValueEnumConst(wireName: r'thumbnail')
  static const AssetListItemKindEnum thumbnail = _$assetListItemKindEnum_thumbnail;
  @BuiltValueEnumConst(wireName: r'export')
  static const AssetListItemKindEnum export_ = _$assetListItemKindEnum_export_;

  static Serializer<AssetListItemKindEnum> get serializer => _$assetListItemKindEnumSerializer;

  const AssetListItemKindEnum._(String name): super(name);

  static BuiltSet<AssetListItemKindEnum> get values => _$assetListItemKindEnumValues;
  static AssetListItemKindEnum valueOf(String name) => _$assetListItemKindEnumValueOf(name);
}

class AssetListItemStatusEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'uploading')
  static const AssetListItemStatusEnum uploading = _$assetListItemStatusEnum_uploading;
  @BuiltValueEnumConst(wireName: r'ready')
  static const AssetListItemStatusEnum ready = _$assetListItemStatusEnum_ready;
  @BuiltValueEnumConst(wireName: r'rejected')
  static const AssetListItemStatusEnum rejected = _$assetListItemStatusEnum_rejected;

  static Serializer<AssetListItemStatusEnum> get serializer => _$assetListItemStatusEnumSerializer;

  const AssetListItemStatusEnum._(String name): super(name);

  static BuiltSet<AssetListItemStatusEnum> get values => _$assetListItemStatusEnumValues;
  static AssetListItemStatusEnum valueOf(String name) => _$assetListItemStatusEnumValueOf(name);
}

