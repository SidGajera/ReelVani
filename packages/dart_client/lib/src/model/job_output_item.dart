//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'job_output_item.g.dart';

/// JobOutputItem
///
/// Properties:
/// * [assetId] 
/// * [errorCode] 
/// * [id] 
/// * [kind] 
/// * [progressPct] 
/// * [state] 
/// * [variant] 
@BuiltValue()
abstract class JobOutputItem implements Built<JobOutputItem, JobOutputItemBuilder> {
  @BuiltValueField(wireName: r'asset_id')
  String? get assetId;

  @BuiltValueField(wireName: r'error_code')
  String? get errorCode;

  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'kind')
  String get kind;

  @BuiltValueField(wireName: r'progress_pct')
  int? get progressPct;

  @BuiltValueField(wireName: r'state')
  JobOutputItemStateEnum get state;
  // enum stateEnum {  queued,  running,  partial,  done,  failed,  cancelled,  };

  @BuiltValueField(wireName: r'variant')
  String? get variant;

  JobOutputItem._();

  factory JobOutputItem([void updates(JobOutputItemBuilder b)]) = _$JobOutputItem;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(JobOutputItemBuilder b) => b
      ..progressPct = 0;

  @BuiltValueSerializer(custom: true)
  static Serializer<JobOutputItem> get serializer => _$JobOutputItemSerializer();
}

class _$JobOutputItemSerializer implements PrimitiveSerializer<JobOutputItem> {
  @override
  final Iterable<Type> types = const [JobOutputItem, _$JobOutputItem];

  @override
  final String wireName = r'JobOutputItem';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    JobOutputItem object, {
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
      specifiedType: const FullType(String),
    );
    if (object.progressPct != null) {
      yield r'progress_pct';
      yield serializers.serialize(
        object.progressPct,
        specifiedType: const FullType(int),
      );
    }
    yield r'state';
    yield serializers.serialize(
      object.state,
      specifiedType: const FullType(JobOutputItemStateEnum),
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
    JobOutputItem object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required JobOutputItemBuilder result,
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
            specifiedType: const FullType(String),
          ) as String;
          result.kind = valueDes;
          break;
        case r'progress_pct':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.progressPct = valueDes;
          break;
        case r'state':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(JobOutputItemStateEnum),
          ) as JobOutputItemStateEnum;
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
  JobOutputItem deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = JobOutputItemBuilder();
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


class JobOutputItemStateEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'queued')
  static const JobOutputItemStateEnum queued = _$jobOutputItemStateEnum_queued;
  @BuiltValueEnumConst(wireName: r'running')
  static const JobOutputItemStateEnum running = _$jobOutputItemStateEnum_running;
  @BuiltValueEnumConst(wireName: r'partial')
  static const JobOutputItemStateEnum partial = _$jobOutputItemStateEnum_partial;
  @BuiltValueEnumConst(wireName: r'done')
  static const JobOutputItemStateEnum done = _$jobOutputItemStateEnum_done;
  @BuiltValueEnumConst(wireName: r'failed')
  static const JobOutputItemStateEnum failed = _$jobOutputItemStateEnum_failed;
  @BuiltValueEnumConst(wireName: r'cancelled')
  static const JobOutputItemStateEnum cancelled = _$jobOutputItemStateEnum_cancelled;

  static Serializer<JobOutputItemStateEnum> get serializer => _$jobOutputItemStateEnumSerializer;

  const JobOutputItemStateEnum._(String name): super(name);

  static BuiltSet<JobOutputItemStateEnum> get values => _$jobOutputItemStateEnumValues;
  static JobOutputItemStateEnum valueOf(String name) => _$jobOutputItemStateEnumValueOf(name);
}

