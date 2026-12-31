//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'provider_status_item.g.dart';

/// ProviderStatusItem
///
/// Properties:
/// * [enabled] 
/// * [keyLast4] 
/// * [keySet] 
/// * [provider] 
@BuiltValue()
abstract class ProviderStatusItem implements Built<ProviderStatusItem, ProviderStatusItemBuilder> {
  @BuiltValueField(wireName: r'enabled')
  bool get enabled;

  @BuiltValueField(wireName: r'key_last4')
  String? get keyLast4;

  @BuiltValueField(wireName: r'key_set')
  bool get keySet;

  @BuiltValueField(wireName: r'provider')
  ProviderStatusItemProviderEnum get provider;
  // enum providerEnum {  openai,  gemini,  claude,  };

  ProviderStatusItem._();

  factory ProviderStatusItem([void updates(ProviderStatusItemBuilder b)]) = _$ProviderStatusItem;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ProviderStatusItemBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ProviderStatusItem> get serializer => _$ProviderStatusItemSerializer();
}

class _$ProviderStatusItemSerializer implements PrimitiveSerializer<ProviderStatusItem> {
  @override
  final Iterable<Type> types = const [ProviderStatusItem, _$ProviderStatusItem];

  @override
  final String wireName = r'ProviderStatusItem';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ProviderStatusItem object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'enabled';
    yield serializers.serialize(
      object.enabled,
      specifiedType: const FullType(bool),
    );
    if (object.keyLast4 != null) {
      yield r'key_last4';
      yield serializers.serialize(
        object.keyLast4,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'key_set';
    yield serializers.serialize(
      object.keySet,
      specifiedType: const FullType(bool),
    );
    yield r'provider';
    yield serializers.serialize(
      object.provider,
      specifiedType: const FullType(ProviderStatusItemProviderEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ProviderStatusItem object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ProviderStatusItemBuilder result,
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
        case r'key_last4':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.keyLast4 = valueDes;
          break;
        case r'key_set':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.keySet = valueDes;
          break;
        case r'provider':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ProviderStatusItemProviderEnum),
          ) as ProviderStatusItemProviderEnum;
          result.provider = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ProviderStatusItem deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ProviderStatusItemBuilder();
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


class ProviderStatusItemProviderEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'openai')
  static const ProviderStatusItemProviderEnum openai = _$providerStatusItemProviderEnum_openai;
  @BuiltValueEnumConst(wireName: r'gemini')
  static const ProviderStatusItemProviderEnum gemini = _$providerStatusItemProviderEnum_gemini;
  @BuiltValueEnumConst(wireName: r'claude')
  static const ProviderStatusItemProviderEnum claude = _$providerStatusItemProviderEnum_claude;

  static Serializer<ProviderStatusItemProviderEnum> get serializer => _$providerStatusItemProviderEnumSerializer;

  const ProviderStatusItemProviderEnum._(String name): super(name);

  static BuiltSet<ProviderStatusItemProviderEnum> get values => _$providerStatusItemProviderEnumValues;
  static ProviderStatusItemProviderEnum valueOf(String name) => _$providerStatusItemProviderEnumValueOf(name);
}

