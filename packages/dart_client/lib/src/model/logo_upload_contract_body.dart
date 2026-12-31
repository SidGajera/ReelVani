//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'logo_upload_contract_body.g.dart';

/// LogoUploadContractBody
///
/// Properties:
/// * [bytes] 
/// * [dominantHex] 
/// * [mime] 
/// * [sha256] 
@BuiltValue()
abstract class LogoUploadContractBody implements Built<LogoUploadContractBody, LogoUploadContractBodyBuilder> {
  @BuiltValueField(wireName: r'bytes')
  int get bytes;

  @BuiltValueField(wireName: r'dominant_hex')
  String? get dominantHex;

  @BuiltValueField(wireName: r'mime')
  LogoUploadContractBodyMimeEnum get mime;
  // enum mimeEnum {  image/png,  image/jpeg,  image/webp,  };

  @BuiltValueField(wireName: r'sha256')
  String get sha256;

  LogoUploadContractBody._();

  factory LogoUploadContractBody([void updates(LogoUploadContractBodyBuilder b)]) = _$LogoUploadContractBody;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(LogoUploadContractBodyBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<LogoUploadContractBody> get serializer => _$LogoUploadContractBodySerializer();
}

class _$LogoUploadContractBodySerializer implements PrimitiveSerializer<LogoUploadContractBody> {
  @override
  final Iterable<Type> types = const [LogoUploadContractBody, _$LogoUploadContractBody];

  @override
  final String wireName = r'LogoUploadContractBody';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    LogoUploadContractBody object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'bytes';
    yield serializers.serialize(
      object.bytes,
      specifiedType: const FullType(int),
    );
    if (object.dominantHex != null) {
      yield r'dominant_hex';
      yield serializers.serialize(
        object.dominantHex,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'mime';
    yield serializers.serialize(
      object.mime,
      specifiedType: const FullType(LogoUploadContractBodyMimeEnum),
    );
    yield r'sha256';
    yield serializers.serialize(
      object.sha256,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    LogoUploadContractBody object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required LogoUploadContractBodyBuilder result,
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
        case r'dominant_hex':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.dominantHex = valueDes;
          break;
        case r'mime':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(LogoUploadContractBodyMimeEnum),
          ) as LogoUploadContractBodyMimeEnum;
          result.mime = valueDes;
          break;
        case r'sha256':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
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
  LogoUploadContractBody deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = LogoUploadContractBodyBuilder();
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


class LogoUploadContractBodyMimeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'image/png')
  static const LogoUploadContractBodyMimeEnum imageSlashPng = _$logoUploadContractBodyMimeEnum_imageSlashPng;
  @BuiltValueEnumConst(wireName: r'image/jpeg')
  static const LogoUploadContractBodyMimeEnum imageSlashJpeg = _$logoUploadContractBodyMimeEnum_imageSlashJpeg;
  @BuiltValueEnumConst(wireName: r'image/webp')
  static const LogoUploadContractBodyMimeEnum imageSlashWebp = _$logoUploadContractBodyMimeEnum_imageSlashWebp;

  static Serializer<LogoUploadContractBodyMimeEnum> get serializer => _$logoUploadContractBodyMimeEnumSerializer;

  const LogoUploadContractBodyMimeEnum._(String name): super(name);

  static BuiltSet<LogoUploadContractBodyMimeEnum> get values => _$logoUploadContractBodyMimeEnumValues;
  static LogoUploadContractBodyMimeEnum valueOf(String name) => _$logoUploadContractBodyMimeEnumValueOf(name);
}

