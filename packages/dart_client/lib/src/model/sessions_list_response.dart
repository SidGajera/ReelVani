//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:reelvani_api/src/model/session_item.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'sessions_list_response.g.dart';

/// SessionsListResponse
///
/// Properties:
/// * [items] 
/// * [nextCursor] 
@BuiltValue()
abstract class SessionsListResponse implements Built<SessionsListResponse, SessionsListResponseBuilder> {
  @BuiltValueField(wireName: r'items')
  BuiltList<SessionItem> get items;

  @BuiltValueField(wireName: r'next_cursor')
  String? get nextCursor;

  SessionsListResponse._();

  factory SessionsListResponse([void updates(SessionsListResponseBuilder b)]) = _$SessionsListResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SessionsListResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SessionsListResponse> get serializer => _$SessionsListResponseSerializer();
}

class _$SessionsListResponseSerializer implements PrimitiveSerializer<SessionsListResponse> {
  @override
  final Iterable<Type> types = const [SessionsListResponse, _$SessionsListResponse];

  @override
  final String wireName = r'SessionsListResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SessionsListResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'items';
    yield serializers.serialize(
      object.items,
      specifiedType: const FullType(BuiltList, [FullType(SessionItem)]),
    );
    if (object.nextCursor != null) {
      yield r'next_cursor';
      yield serializers.serialize(
        object.nextCursor,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    SessionsListResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SessionsListResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(SessionItem)]),
          ) as BuiltList<SessionItem>;
          result.items.replace(valueDes);
          break;
        case r'next_cursor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.nextCursor = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SessionsListResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SessionsListResponseBuilder();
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


