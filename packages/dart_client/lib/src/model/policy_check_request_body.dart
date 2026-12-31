//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'policy_check_request_body.g.dart';

/// PolicyCheckRequestBody
///
/// Properties:
/// * [hasOrganicProof] 
/// * [musicLicenceId] 
/// * [transcriptText] 
@BuiltValue()
abstract class PolicyCheckRequestBody implements Built<PolicyCheckRequestBody, PolicyCheckRequestBodyBuilder> {
  @BuiltValueField(wireName: r'has_organic_proof')
  bool? get hasOrganicProof;

  @BuiltValueField(wireName: r'music_licence_id')
  String? get musicLicenceId;

  @BuiltValueField(wireName: r'transcript_text')
  String? get transcriptText;

  PolicyCheckRequestBody._();

  factory PolicyCheckRequestBody([void updates(PolicyCheckRequestBodyBuilder b)]) = _$PolicyCheckRequestBody;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PolicyCheckRequestBodyBuilder b) => b
      ..hasOrganicProof = false;

  @BuiltValueSerializer(custom: true)
  static Serializer<PolicyCheckRequestBody> get serializer => _$PolicyCheckRequestBodySerializer();
}

class _$PolicyCheckRequestBodySerializer implements PrimitiveSerializer<PolicyCheckRequestBody> {
  @override
  final Iterable<Type> types = const [PolicyCheckRequestBody, _$PolicyCheckRequestBody];

  @override
  final String wireName = r'PolicyCheckRequestBody';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PolicyCheckRequestBody object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.hasOrganicProof != null) {
      yield r'has_organic_proof';
      yield serializers.serialize(
        object.hasOrganicProof,
        specifiedType: const FullType(bool),
      );
    }
    if (object.musicLicenceId != null) {
      yield r'music_licence_id';
      yield serializers.serialize(
        object.musicLicenceId,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.transcriptText != null) {
      yield r'transcript_text';
      yield serializers.serialize(
        object.transcriptText,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    PolicyCheckRequestBody object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PolicyCheckRequestBodyBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'has_organic_proof':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.hasOrganicProof = valueDes;
          break;
        case r'music_licence_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.musicLicenceId = valueDes;
          break;
        case r'transcript_text':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.transcriptText = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  PolicyCheckRequestBody deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PolicyCheckRequestBodyBuilder();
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


