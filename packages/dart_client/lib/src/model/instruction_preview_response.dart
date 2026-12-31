//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:reelvani_api/src/model/suggestion_item.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'instruction_preview_response.g.dart';

/// InstructionPreviewResponse
///
/// Properties:
/// * [degraded] 
/// * [degradedReason] 
/// * [requiresApproval] 
/// * [suggestion] 
@BuiltValue()
abstract class InstructionPreviewResponse implements Built<InstructionPreviewResponse, InstructionPreviewResponseBuilder> {
  @BuiltValueField(wireName: r'degraded')
  bool? get degraded;

  @BuiltValueField(wireName: r'degraded_reason')
  String? get degradedReason;

  @BuiltValueField(wireName: r'requires_approval')
  InstructionPreviewResponseRequiresApprovalEnum? get requiresApproval;
  // enum requiresApprovalEnum {  true,  };

  @BuiltValueField(wireName: r'suggestion')
  SuggestionItem get suggestion;

  InstructionPreviewResponse._();

  factory InstructionPreviewResponse([void updates(InstructionPreviewResponseBuilder b)]) = _$InstructionPreviewResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(InstructionPreviewResponseBuilder b) => b
      ..degraded = false
      ..requiresApproval = InstructionPreviewResponseRequiresApprovalEnum.valueOf(true);

  @BuiltValueSerializer(custom: true)
  static Serializer<InstructionPreviewResponse> get serializer => _$InstructionPreviewResponseSerializer();
}

class _$InstructionPreviewResponseSerializer implements PrimitiveSerializer<InstructionPreviewResponse> {
  @override
  final Iterable<Type> types = const [InstructionPreviewResponse, _$InstructionPreviewResponse];

  @override
  final String wireName = r'InstructionPreviewResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    InstructionPreviewResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.degraded != null) {
      yield r'degraded';
      yield serializers.serialize(
        object.degraded,
        specifiedType: const FullType(bool),
      );
    }
    if (object.degradedReason != null) {
      yield r'degraded_reason';
      yield serializers.serialize(
        object.degradedReason,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.requiresApproval != null) {
      yield r'requires_approval';
      yield serializers.serialize(
        object.requiresApproval,
        specifiedType: const FullType(InstructionPreviewResponseRequiresApprovalEnum),
      );
    }
    yield r'suggestion';
    yield serializers.serialize(
      object.suggestion,
      specifiedType: const FullType(SuggestionItem),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    InstructionPreviewResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required InstructionPreviewResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'degraded':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.degraded = valueDes;
          break;
        case r'degraded_reason':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.degradedReason = valueDes;
          break;
        case r'requires_approval':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(InstructionPreviewResponseRequiresApprovalEnum),
          ) as InstructionPreviewResponseRequiresApprovalEnum?;
          if (valueDes == null) continue;
          result.requiresApproval = valueDes;
          break;
        case r'suggestion':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(SuggestionItem),
          ) as SuggestionItem;
          result.suggestion.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  InstructionPreviewResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = InstructionPreviewResponseBuilder();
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


class InstructionPreviewResponseRequiresApprovalEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'true')
  static const InstructionPreviewResponseRequiresApprovalEnum true_ = _$instructionPreviewResponseRequiresApprovalEnum_true_;

  static Serializer<InstructionPreviewResponseRequiresApprovalEnum> get serializer => _$instructionPreviewResponseRequiresApprovalEnumSerializer;

  const InstructionPreviewResponseRequiresApprovalEnum._(String name): super(name);

  static BuiltSet<InstructionPreviewResponseRequiresApprovalEnum> get values => _$instructionPreviewResponseRequiresApprovalEnumValues;
  static InstructionPreviewResponseRequiresApprovalEnum valueOf(String name) => _$instructionPreviewResponseRequiresApprovalEnumValueOf(name);
}

