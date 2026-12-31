//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'provider_toggle_body.g.dart';

/// ProviderToggleBody
///
/// Properties:
/// * [enabled] 
@BuiltValue()
abstract class ProviderToggleBody implements Built<ProviderToggleBody, ProviderToggleBodyBuilder> {
  @BuiltValueField(wireName: r'enabled')
  bool get enabled;

  ProviderToggleBody._();

  factory ProviderToggleBody([void updates(ProviderToggleBodyBuilder b)]) = _$ProviderToggleBody;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ProviderToggleBodyBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ProviderToggleBody> get serializer => _$ProviderToggleBodySerializer();
}

class _$ProviderToggleBodySerializer implements PrimitiveSerializer<ProviderToggleBody> {
  @override
  final Iterable<Type> types = const [ProviderToggleBody, _$ProviderToggleBody];

  @override
  final String wireName = r'ProviderToggleBody';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ProviderToggleBody object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'enabled';
    yield serializers.serialize(
      object.enabled,
      specifiedType: const FullType(bool),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ProviderToggleBody object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ProviderToggleBodyBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'enabled':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.enabled = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ProviderToggleBody deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ProviderToggleBodyBuilder();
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


