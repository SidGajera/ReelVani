import 'package:test/test.dart';
import 'package:reelvani_api/reelvani_api.dart';


/// tests for AdminAiApi
void main() {
  final instance = ReelvaniApi().getAdminAiApi();

  group(AdminAiApi, () {
    // Get Admin Ai Dashboard
    //
    //Future<AdminDashboardResponse> getAdminAiDashboardV1AdminAiDashboardGet({ String xAdminUserId }) async
    test('test getAdminAiDashboardV1AdminAiDashboardGet', () async {
      // TODO
    });

    // List Providers
    //
    //Future<BuiltList<ProviderStatusItem>> listProvidersV1AdminAiProvidersGet({ String xAdminUserId }) async
    test('test listProvidersV1AdminAiProvidersGet', () async {
      // TODO
    });

    // List Routes
    //
    //Future<BuiltList<RouteItem>> listRoutesV1AdminAiRoutesGet({ String xAdminUserId }) async
    test('test listRoutesV1AdminAiRoutesGet', () async {
      // TODO
    });

    // Set Global Kill Switch
    //
    //Future<KillSwitchResponse> setGlobalKillSwitchV1AdminAiKillSwitchPut(KillSwitchBody killSwitchBody, { String xCSRFToken, String xAdminUserId, String adminCsrf }) async
    test('test setGlobalKillSwitchV1AdminAiKillSwitchPut', () async {
      // TODO
    });

    // Test Provider Connection
    //
    //Future<ProviderTestResponse> testProviderConnectionV1AdminAiProvidersProviderTestPost(String provider, { String xCSRFToken, String xAdminUserId, String adminCsrf }) async
    test('test testProviderConnectionV1AdminAiProvidersProviderTestPost', () async {
      // TODO
    });

    // Toggle Provider
    //
    //Future<ProviderStatusItem> toggleProviderV1AdminAiProvidersProviderPut(String provider, ProviderToggleBody providerToggleBody, { String xCSRFToken, String xAdminUserId, String adminCsrf }) async
    test('test toggleProviderV1AdminAiProvidersProviderPut', () async {
      // TODO
    });

    // Update Route
    //
    //Future<RouteItem> updateRouteV1AdminAiRoutesTaskPut(String task, RouteUpdateBody routeUpdateBody, { String xCSRFToken, String xAdminUserId, String adminCsrf }) async
    test('test updateRouteV1AdminAiRoutesTaskPut', () async {
      // TODO
    });

  });
}
