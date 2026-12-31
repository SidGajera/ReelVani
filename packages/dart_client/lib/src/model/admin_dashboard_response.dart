//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:reelvani_api/src/model/provider_status_item.dart';
import 'package:built_collection/built_collection.dart';
import 'package:reelvani_api/src/model/route_item.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'admin_dashboard_response.g.dart';

/// AdminDashboardResponse
///
/// Properties:
/// * [capAlert80pct] 
/// * [effectiveAiEnabled] 
/// * [globalMonthlyCapMicro] 
/// * [globalMonthlySpentMicro] 
/// * [providers] 
/// * [routes] 
/// * [warnings] 
@BuiltValue()
abstract class AdminDashboardResponse implements Built<AdminDashboardResponse, AdminDashboardResponseBuilder> {
  @BuiltValueField(wireName: r'cap_alert_80pct')
  bool get capAlert80pct;

  @BuiltValueField(wireName: r'effective_ai_enabled')
  bool get effectiveAiEnabled;

  @BuiltValueField(wireName: r'global_monthly_cap_micro')
  int get globalMonthlyCapMicro;

  @BuiltValueField(wireName: r'global_monthly_spent_micro')
  int get globalMonthlySpentMicro;

  @BuiltValueField(wireName: r'providers')
  BuiltList<ProviderStatusItem> get providers;

  @BuiltValueField(wireName: r'routes')
  BuiltList<RouteItem> get routes;

  @BuiltValueField(wireName: r'warnings')
  BuiltList<String> get warnings;

  AdminDashboardResponse._();

  factory AdminDashboardResponse([void updates(AdminDashboardResponseBuilder b)]) = _$AdminDashboardResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AdminDashboardResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AdminDashboardResponse> get serializer => _$AdminDashboardResponseSerializer();
}

class _$AdminDashboardResponseSerializer implements PrimitiveSerializer<AdminDashboardResponse> {
  @override
  final Iterable<Type> types = const [AdminDashboardResponse, _$AdminDashboardResponse];

  @override
  final String wireName = r'AdminDashboardResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AdminDashboardResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'cap_alert_80pct';
    yield serializers.serialize(
      object.capAlert80pct,
      specifiedType: const FullType(bool),
    );
    yield r'effective_ai_enabled';
    yield serializers.serialize(
      object.effectiveAiEnabled,
      specifiedType: const FullType(bool),
    );
    yield r'global_monthly_cap_micro';
    yield serializers.serialize(
      object.globalMonthlyCapMicro,
      specifiedType: const FullType(int),
    );
    yield r'global_monthly_spent_micro';
    yield serializers.serialize(
      object.globalMonthlySpentMicro,
      specifiedType: const FullType(int),
    );
    yield r'providers';
    yield serializers.serialize(
      object.providers,
      specifiedType: const FullType(BuiltList, [FullType(ProviderStatusItem)]),
    );
    yield r'routes';
    yield serializers.serialize(
      object.routes,
      specifiedType: const FullType(BuiltList, [FullType(RouteItem)]),
    );
    yield r'warnings';
    yield serializers.serialize(
      object.warnings,
      specifiedType: const FullType(BuiltList, [FullType(String)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AdminDashboardResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AdminDashboardResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'cap_alert_80pct':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.capAlert80pct = valueDes;
          break;
        case r'effective_ai_enabled':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.effectiveAiEnabled = valueDes;
          break;
        case r'global_monthly_cap_micro':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.globalMonthlyCapMicro = valueDes;
          break;
        case r'global_monthly_spent_micro':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.globalMonthlySpentMicro = valueDes;
          break;
        case r'providers':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(ProviderStatusItem)]),
          ) as BuiltList<ProviderStatusItem>;
          result.providers.replace(valueDes);
          break;
        case r'routes':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(RouteItem)]),
          ) as BuiltList<RouteItem>;
          result.routes.replace(valueDes);
          break;
        case r'warnings':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.warnings.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AdminDashboardResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AdminDashboardResponseBuilder();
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


