//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'music_policy_check_body.g.dart';

/// MusicPolicyCheckBody
///
/// Properties:
/// * [licenceId] 
@BuiltValue()
abstract class MusicPolicyCheckBody implements Built<MusicPolicyCheckBody, MusicPolicyCheckBodyBuilder> {
  @BuiltValueField(wireName: r'licence_id')
  String? get licenceId;

  MusicPolicyCheckBody._();

  factory MusicPolicyCheckBody([void updates(MusicPolicyCheckBodyBuilder b)]) = _$MusicPolicyCheckBody;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MusicPolicyCheckBodyBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<MusicPolicyCheckBody> get serializer => _$MusicPolicyCheckBodySerializer();
}

class _$MusicPolicyCheckBodySerializer implements PrimitiveSerializer<MusicPolicyCheckBody> {
  @override
  final Iterable<Type> types = const [MusicPolicyCheckBody, _$MusicPolicyCheckBody];

  @override
  final String wireName = r'MusicPolicyCheckBody';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    MusicPolicyCheckBody object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.licenceId != null) {
      yield r'licence_id';
      yield serializers.serialize(
        object.licenceId,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    MusicPolicyCheckBody object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required MusicPolicyCheckBodyBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'licence_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.licenceId = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  MusicPolicyCheckBody deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MusicPolicyCheckBodyBuilder();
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


