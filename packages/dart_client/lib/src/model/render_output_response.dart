//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'render_output_response.g.dart';

/// RenderOutputResponse
///
/// Properties:
/// * [assetId] 
/// * [errorCode] 
/// * [id] 
/// * [kind] 
/// * [state] 
/// * [variant] 
@BuiltValue()
abstract class RenderOutputResponse implements Built<RenderOutputResponse, RenderOutputResponseBuilder> {
  @BuiltValueField(wireName: r'asset_id')
  String? get assetId;

  @BuiltValueField(wireName: r'error_code')
  String? get errorCode;

  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'kind')
  RenderOutputResponseKindEnum get kind;
  // enum kindEnum {  reel_mp4,  square_mp4,  cover_jpg,  captions_srt,  audio_mp3,  lang_variant,  hook_variant,  };

  @BuiltValueField(wireName: r'state')
  RenderOutputResponseStateEnum get state;
  // enum stateEnum {  queued,  running,  partial,  done,  failed,  cancelled,  };

  @BuiltValueField(wireName: r'variant')
  String? get variant;

  RenderOutputResponse._();

  factory RenderOutputResponse([void updates(RenderOutputResponseBuilder b)]) = _$RenderOutputResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(RenderOutputResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<RenderOutputResponse> get serializer => _$RenderOutputResponseSerializer();
}

class _$RenderOutputResponseSerializer implements PrimitiveSerializer<RenderOutputResponse> {
  @override
  final Iterable<Type> types = const [RenderOutputResponse, _$RenderOutputResponse];

  @override
  final String wireName = r'RenderOutputResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    RenderOutputResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.assetId != null) {
      yield r'asset_id';
      yield serializers.serialize(
        object.assetId,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.errorCode != null) {
      yield r'error_code';
      yield serializers.serialize(
        object.errorCode,
        specifiedType: const FullType.nullable(String),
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
      specifiedType: const FullType(RenderOutputResponseKindEnum),
    );
    yield r'state';
    yield serializers.serialize(
      object.state,
      specifiedType: const FullType(RenderOutputResponseStateEnum),
    );
    if (object.variant != null) {
      yield r'variant';
      yield serializers.serialize(
        object.variant,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    RenderOutputResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required RenderOutputResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'asset_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.assetId = valueDes;
          break;
        case r'error_code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.errorCode = valueDes;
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
            specifiedType: const FullType(RenderOutputResponseKindEnum),
          ) as RenderOutputResponseKindEnum;
          result.kind = valueDes;
          break;
        case r'state':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(RenderOutputResponseStateEnum),
          ) as RenderOutputResponseStateEnum;
          result.state = valueDes;
          break;
        case r'variant':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.variant = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  RenderOutputResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = RenderOutputResponseBuilder();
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


class RenderOutputResponseKindEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'reel_mp4')
  static const RenderOutputResponseKindEnum reelMp4 = _$renderOutputResponseKindEnum_reelMp4;
  @BuiltValueEnumConst(wireName: r'square_mp4')
  static const RenderOutputResponseKindEnum squareMp4 = _$renderOutputResponseKindEnum_squareMp4;
  @BuiltValueEnumConst(wireName: r'cover_jpg')
  static const RenderOutputResponseKindEnum coverJpg = _$renderOutputResponseKindEnum_coverJpg;
  @BuiltValueEnumConst(wireName: r'captions_srt')
  static const RenderOutputResponseKindEnum captionsSrt = _$renderOutputResponseKindEnum_captionsSrt;
  @BuiltValueEnumConst(wireName: r'audio_mp3')
  static const RenderOutputResponseKindEnum audioMp3 = _$renderOutputResponseKindEnum_audioMp3;
  @BuiltValueEnumConst(wireName: r'lang_variant')
  static const RenderOutputResponseKindEnum langVariant = _$renderOutputResponseKindEnum_langVariant;
  @BuiltValueEnumConst(wireName: r'hook_variant')
  static const RenderOutputResponseKindEnum hookVariant = _$renderOutputResponseKindEnum_hookVariant;

  static Serializer<RenderOutputResponseKindEnum> get serializer => _$renderOutputResponseKindEnumSerializer;

  const RenderOutputResponseKindEnum._(String name): super(name);

  static BuiltSet<RenderOutputResponseKindEnum> get values => _$renderOutputResponseKindEnumValues;
  static RenderOutputResponseKindEnum valueOf(String name) => _$renderOutputResponseKindEnumValueOf(name);
}

class RenderOutputResponseStateEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'queued')
  static const RenderOutputResponseStateEnum queued = _$renderOutputResponseStateEnum_queued;
  @BuiltValueEnumConst(wireName: r'running')
  static const RenderOutputResponseStateEnum running = _$renderOutputResponseStateEnum_running;
  @BuiltValueEnumConst(wireName: r'partial')
  static const RenderOutputResponseStateEnum partial = _$renderOutputResponseStateEnum_partial;
  @BuiltValueEnumConst(wireName: r'done')
  static const RenderOutputResponseStateEnum done = _$renderOutputResponseStateEnum_done;
  @BuiltValueEnumConst(wireName: r'failed')
  static const RenderOutputResponseStateEnum failed = _$renderOutputResponseStateEnum_failed;
  @BuiltValueEnumConst(wireName: r'cancelled')
  static const RenderOutputResponseStateEnum cancelled = _$renderOutputResponseStateEnum_cancelled;

  static Serializer<RenderOutputResponseStateEnum> get serializer => _$renderOutputResponseStateEnumSerializer;

  const RenderOutputResponseStateEnum._(String name): super(name);

  static BuiltSet<RenderOutputResponseStateEnum> get values => _$renderOutputResponseStateEnumValues;
  static RenderOutputResponseStateEnum valueOf(String name) => _$renderOutputResponseStateEnumValueOf(name);
}

