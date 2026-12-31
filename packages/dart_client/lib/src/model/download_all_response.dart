//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'download_all_response.g.dart';

/// DownloadAllResponse
///
/// Properties:
/// * [jobId] 
/// * [message] 
/// * [outputCount] 
/// * [status] 
@BuiltValue()
abstract class DownloadAllResponse implements Built<DownloadAllResponse, DownloadAllResponseBuilder> {
  @BuiltValueField(wireName: r'job_id')
  String get jobId;

  @BuiltValueField(wireName: r'message')
  String? get message;

  @BuiltValueField(wireName: r'output_count')
  int get outputCount;

  @BuiltValueField(wireName: r'status')
  DownloadAllResponseStatusEnum? get status;
  // enum statusEnum {  queued,  };

  DownloadAllResponse._();

  factory DownloadAllResponse([void updates(DownloadAllResponseBuilder b)]) = _$DownloadAllResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(DownloadAllResponseBuilder b) => b
      ..message = 'Preparing your ZIP download. Your files stay private.'
      ..status = DownloadAllResponseStatusEnum.valueOf('queued');

  @BuiltValueSerializer(custom: true)
  static Serializer<DownloadAllResponse> get serializer => _$DownloadAllResponseSerializer();
}

class _$DownloadAllResponseSerializer implements PrimitiveSerializer<DownloadAllResponse> {
  @override
  final Iterable<Type> types = const [DownloadAllResponse, _$DownloadAllResponse];

  @override
  final String wireName = r'DownloadAllResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    DownloadAllResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'job_id';
    yield serializers.serialize(
      object.jobId,
      specifiedType: const FullType(String),
    );
    if (object.message != null) {
      yield r'message';
      yield serializers.serialize(
        object.message,
        specifiedType: const FullType(String),
      );
    }
    yield r'output_count';
    yield serializers.serialize(
      object.outputCount,
      specifiedType: const FullType(int),
    );
    if (object.status != null) {
      yield r'status';
      yield serializers.serialize(
        object.status,
        specifiedType: const FullType(DownloadAllResponseStatusEnum),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    DownloadAllResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required DownloadAllResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'job_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.jobId = valueDes;
          break;
        case r'message':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.message = valueDes;
          break;
        case r'output_count':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.outputCount = valueDes;
          break;
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DownloadAllResponseStatusEnum),
          ) as DownloadAllResponseStatusEnum?;
          if (valueDes == null) continue;
          result.status = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  DownloadAllResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = DownloadAllResponseBuilder();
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


class DownloadAllResponseStatusEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'queued')
  static const DownloadAllResponseStatusEnum queued = _$downloadAllResponseStatusEnum_queued;

  static Serializer<DownloadAllResponseStatusEnum> get serializer => _$downloadAllResponseStatusEnumSerializer;

  const DownloadAllResponseStatusEnum._(String name): super(name);

  static BuiltSet<DownloadAllResponseStatusEnum> get values => _$downloadAllResponseStatusEnumValues;
  static DownloadAllResponseStatusEnum valueOf(String name) => _$downloadAllResponseStatusEnumValueOf(name);
}

