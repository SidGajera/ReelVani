//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:reelvani_api/src/model/suggestion_item.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'suggestions_response.g.dart';

/// SuggestionsResponse
///
/// Properties:
/// * [hookFix] 
/// * [hookScore] 
/// * [items] 
/// * [projectId] 
@BuiltValue()
abstract class SuggestionsResponse implements Built<SuggestionsResponse, SuggestionsResponseBuilder> {
  @BuiltValueField(wireName: r'hook_fix')
  String? get hookFix;

  @BuiltValueField(wireName: r'hook_score')
  int? get hookScore;

  @BuiltValueField(wireName: r'items')
  BuiltList<SuggestionItem>? get items;

  @BuiltValueField(wireName: r'project_id')
  String get projectId;

  SuggestionsResponse._();

  factory SuggestionsResponse([void updates(SuggestionsResponseBuilder b)]) = _$SuggestionsResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SuggestionsResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SuggestionsResponse> get serializer => _$SuggestionsResponseSerializer();
}

class _$SuggestionsResponseSerializer implements PrimitiveSerializer<SuggestionsResponse> {
  @override
  final Iterable<Type> types = const [SuggestionsResponse, _$SuggestionsResponse];

  @override
  final String wireName = r'SuggestionsResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SuggestionsResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.hookFix != null) {
      yield r'hook_fix';
      yield serializers.serialize(
        object.hookFix,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.hookScore != null) {
      yield r'hook_score';
      yield serializers.serialize(
        object.hookScore,
        specifiedType: const FullType.nullable(int),
      );
    }
    if (object.items != null) {
      yield r'items';
      yield serializers.serialize(
        object.items,
        specifiedType: const FullType(BuiltList, [FullType(SuggestionItem)]),
      );
    }
    yield r'project_id';
    yield serializers.serialize(
      object.projectId,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    SuggestionsResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SuggestionsResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'hook_fix':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.hookFix = valueDes;
          break;
        case r'hook_score':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.hookScore = valueDes;
          break;
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(SuggestionItem)]),
          ) as BuiltList<SuggestionItem>?;
          if (valueDes == null) continue;
          result.items.replace(valueDes);
          break;
        case r'project_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.projectId = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SuggestionsResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SuggestionsResponseBuilder();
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


