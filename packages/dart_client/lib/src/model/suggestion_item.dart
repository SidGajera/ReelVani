//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/json_object.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'suggestion_item.g.dart';

/// SuggestionItem
///
/// Properties:
/// * [applied] 
/// * [description] 
/// * [id] 
/// * [kind] 
/// * [payload] 
/// * [score] 
/// * [title] 
@BuiltValue()
abstract class SuggestionItem implements Built<SuggestionItem, SuggestionItemBuilder> {
  @BuiltValueField(wireName: r'applied')
  bool? get applied;

  @BuiltValueField(wireName: r'description')
  String get description;

  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'kind')
  SuggestionItemKindEnum get kind;
  // enum kindEnum {  dead_air,  jump_cut,  punch_in,  hook_fix,  typed_instruction,  };

  @BuiltValueField(wireName: r'payload')
  BuiltMap<String, JsonObject?>? get payload;

  @BuiltValueField(wireName: r'score')
  int? get score;

  @BuiltValueField(wireName: r'title')
  String get title;

  SuggestionItem._();

  factory SuggestionItem([void updates(SuggestionItemBuilder b)]) = _$SuggestionItem;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SuggestionItemBuilder b) => b
      ..applied = false;

  @BuiltValueSerializer(custom: true)
  static Serializer<SuggestionItem> get serializer => _$SuggestionItemSerializer();
}

class _$SuggestionItemSerializer implements PrimitiveSerializer<SuggestionItem> {
  @override
  final Iterable<Type> types = const [SuggestionItem, _$SuggestionItem];

  @override
  final String wireName = r'SuggestionItem';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SuggestionItem object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.applied != null) {
      yield r'applied';
      yield serializers.serialize(
        object.applied,
        specifiedType: const FullType(bool),
      );
    }
    yield r'description';
    yield serializers.serialize(
      object.description,
      specifiedType: const FullType(String),
    );
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'kind';
    yield serializers.serialize(
      object.kind,
      specifiedType: const FullType(SuggestionItemKindEnum),
    );
    if (object.payload != null) {
      yield r'payload';
      yield serializers.serialize(
        object.payload,
        specifiedType: const FullType(BuiltMap, [FullType(String), FullType.nullable(JsonObject)]),
      );
    }
    if (object.score != null) {
      yield r'score';
      yield serializers.serialize(
        object.score,
        specifiedType: const FullType.nullable(int),
      );
    }
    yield r'title';
    yield serializers.serialize(
      object.title,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    SuggestionItem object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SuggestionItemBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'applied':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.applied = valueDes;
          break;
        case r'description':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.description = valueDes;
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
            specifiedType: const FullType(SuggestionItemKindEnum),
          ) as SuggestionItemKindEnum;
          result.kind = valueDes;
          break;
        case r'payload':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltMap, [FullType(String), FullType.nullable(JsonObject)]),
          ) as BuiltMap<String, JsonObject?>?;
          if (valueDes == null) continue;
          result.payload.replace(valueDes);
          break;
        case r'score':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.score = valueDes;
          break;
        case r'title':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.title = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SuggestionItem deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SuggestionItemBuilder();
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


class SuggestionItemKindEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'dead_air')
  static const SuggestionItemKindEnum deadAir = _$suggestionItemKindEnum_deadAir;
  @BuiltValueEnumConst(wireName: r'jump_cut')
  static const SuggestionItemKindEnum jumpCut = _$suggestionItemKindEnum_jumpCut;
  @BuiltValueEnumConst(wireName: r'punch_in')
  static const SuggestionItemKindEnum punchIn = _$suggestionItemKindEnum_punchIn;
  @BuiltValueEnumConst(wireName: r'hook_fix')
  static const SuggestionItemKindEnum hookFix = _$suggestionItemKindEnum_hookFix;
  @BuiltValueEnumConst(wireName: r'typed_instruction')
  static const SuggestionItemKindEnum typedInstruction = _$suggestionItemKindEnum_typedInstruction;

  static Serializer<SuggestionItemKindEnum> get serializer => _$suggestionItemKindEnumSerializer;

  const SuggestionItemKindEnum._(String name): super(name);

  static BuiltSet<SuggestionItemKindEnum> get values => _$suggestionItemKindEnumValues;
  static SuggestionItemKindEnum valueOf(String name) => _$suggestionItemKindEnumValueOf(name);
}

