import 'package:test/test.dart';
import 'package:reelvani_api/reelvani_api.dart';


/// tests for AdminApiApi
void main() {
  final instance = ReelvaniApi().getAdminApiApi();

  group(AdminApiApi, () {
    // Admin Ai Control
    //
    //Future<BuiltMap<String, JsonObject?>> adminAiControlAdminApiAiGet({ String rvAdminSession }) async
    test('test adminAiControlAdminApiAiGet', () async {
      // TODO
    });

    // Admin Ai Usage
    //
    //Future<BuiltMap<String, JsonObject?>> adminAiUsageAdminApiAiUsageGet({ int limit, String rvAdminSession }) async
    test('test adminAiUsageAdminApiAiUsageGet', () async {
      // TODO
    });

    // Admin Change Subscription Plan
    //
    //Future<BuiltMap<String, JsonObject?>> adminChangeSubscriptionPlanAdminApiSubscriptionsSubIdChangePlanPost(String subId, PlanChangeBody planChangeBody, { String xCSRFToken, String rvAdminCsrf, String rvAdminSession }) async
    test('test adminChangeSubscriptionPlanAdminApiSubscriptionsSubIdChangePlanPost', () async {
      // TODO
    });

    // Admin Create Policy Rule
    //
    //Future<BuiltMap<String, JsonObject?>> adminCreatePolicyRuleAdminApiPolicyRulesPost(PolicyRuleBody policyRuleBody, { String xCSRFToken, String rvAdminCsrf, String rvAdminSession }) async
    test('test adminCreatePolicyRuleAdminApiPolicyRulesPost', () async {
      // TODO
    });

    // Admin Export Waitlist Csv
    //
    //Future<JsonObject> adminExportWaitlistCsvAdminApiWaitlistExportCsvGet({ String rvAdminSession }) async
    test('test adminExportWaitlistCsvAdminApiWaitlistExportCsvGet', () async {
      // TODO
    });

    // Admin Get Settings
    //
    //Future<BuiltMap<String, JsonObject?>> adminGetSettingsAdminApiSettingsGet({ String rvAdminSession }) async
    test('test adminGetSettingsAdminApiSettingsGet', () async {
      // TODO
    });

    // Admin List Audit Log
    //
    //Future<BuiltMap<String, JsonObject?>> adminListAuditLogAdminApiAuditLogGet({ int limit, String rvAdminSession }) async
    test('test adminListAuditLogAdminApiAuditLogGet', () async {
      // TODO
    });

    // Admin List Jobs
    //
    //Future<BuiltMap<String, JsonObject?>> adminListJobsAdminApiJobsGet({ int limit, String rvAdminSession }) async
    test('test adminListJobsAdminApiJobsGet', () async {
      // TODO
    });

    // Admin List Plans
    //
    //Future<BuiltMap<String, JsonObject?>> adminListPlansAdminApiPlansGet({ String rvAdminSession }) async
    test('test adminListPlansAdminApiPlansGet', () async {
      // TODO
    });

    // Admin List Policy Rules
    //
    //Future<BuiltMap<String, JsonObject?>> adminListPolicyRulesAdminApiPolicyRulesGet({ int limit, String rvAdminSession }) async
    test('test adminListPolicyRulesAdminApiPolicyRulesGet', () async {
      // TODO
    });

    // Admin List Subscriptions
    //
    //Future<BuiltMap<String, JsonObject?>> adminListSubscriptionsAdminApiSubscriptionsGet({ int limit, String rvAdminSession }) async
    test('test adminListSubscriptionsAdminApiSubscriptionsGet', () async {
      // TODO
    });

    // Admin List Tickets
    //
    //Future<BuiltMap<String, JsonObject?>> adminListTicketsAdminApiTicketsGet({ int limit, String status, String rvAdminSession }) async
    test('test adminListTicketsAdminApiTicketsGet', () async {
      // TODO
    });

    // Admin List Users
    //
    //Future<BuiltMap<String, JsonObject?>> adminListUsersAdminApiUsersGet({ int limit, String rvAdminSession }) async
    test('test adminListUsersAdminApiUsersGet', () async {
      // TODO
    });

    // Admin List Waitlist
    //
    //Future<BuiltMap<String, JsonObject?>> adminListWaitlistAdminApiWaitlistGet({ int limit, int offset, String rvAdminSession }) async
    test('test adminListWaitlistAdminApiWaitlistGet', () async {
      // TODO
    });

    // Admin Login
    //
    //Future<BuiltMap<String, JsonObject?>> adminLoginAdminApiAuthLoginPost(AdminLoginBody adminLoginBody) async
    test('test adminLoginAdminApiAuthLoginPost', () async {
      // TODO
    });

    // Admin Logout
    //
    //Future<BuiltMap<String, String?>> adminLogoutAdminApiAuthLogoutPost({ String rvAdminSession }) async
    test('test adminLogoutAdminApiAuthLogoutPost', () async {
      // TODO
    });

    // Admin Me
    //
    //Future<BuiltMap<String, JsonObject?>> adminMeAdminApiAuthMeGet({ String rvAdminSession }) async
    test('test adminMeAdminApiAuthMeGet', () async {
      // TODO
    });

    // Admin Overview
    //
    //Future<BuiltMap<String, JsonObject?>> adminOverviewAdminApiOverviewGet({ String rvAdminSession }) async
    test('test adminOverviewAdminApiOverviewGet', () async {
      // TODO
    });

    // Admin Refund Subscription
    //
    //Future<BuiltMap<String, JsonObject?>> adminRefundSubscriptionAdminApiSubscriptionsSubIdRefundPost(String subId, ReasonOnlyBody reasonOnlyBody, { String xCSRFToken, String rvAdminCsrf, String rvAdminSession }) async
    test('test adminRefundSubscriptionAdminApiSubscriptionsSubIdRefundPost', () async {
      // TODO
    });

    // Admin Reply Ticket
    //
    //Future<BuiltMap<String, JsonObject?>> adminReplyTicketAdminApiTicketsTicketIdRepliesPost(String ticketId, AdminTicketReplyBody adminTicketReplyBody, { String xCSRFToken, String rvAdminCsrf, String rvAdminSession }) async
    test('test adminReplyTicketAdminApiTicketsTicketIdRepliesPost', () async {
      // TODO
    });

    // Admin Resolve Ticket
    //
    //Future<BuiltMap<String, JsonObject?>> adminResolveTicketAdminApiTicketsTicketIdResolvePost(String ticketId, { String xCSRFToken, String rvAdminCsrf, String rvAdminSession }) async
    test('test adminResolveTicketAdminApiTicketsTicketIdResolvePost', () async {
      // TODO
    });

    // Admin Set Flag
    //
    //Future<BuiltMap<String, JsonObject?>> adminSetFlagAdminApiSettingsFlagsKeyPut(String key, ReasonToggleBody reasonToggleBody, { String xCSRFToken, String rvAdminCsrf, String rvAdminSession }) async
    test('test adminSetFlagAdminApiSettingsFlagsKeyPut', () async {
      // TODO
    });

    // Admin Suspend User
    //
    //Future<BuiltMap<String, JsonObject?>> adminSuspendUserAdminApiUsersUserIdSuspendPost(String userId, ReasonOnlyBody reasonOnlyBody, { String xCSRFToken, String rvAdminCsrf, String rvAdminSession }) async
    test('test adminSuspendUserAdminApiUsersUserIdSuspendPost', () async {
      // TODO
    });

    // Admin System Health
    //
    //Future<BuiltMap<String, JsonObject?>> adminSystemHealthAdminApiSystemHealthGet({ String rvAdminSession }) async
    test('test adminSystemHealthAdminApiSystemHealthGet', () async {
      // TODO
    });

    // Admin Test Provider
    //
    //Future<BuiltMap<String, JsonObject?>> adminTestProviderAdminApiAiProvidersProviderTestPost(String provider, { String xCSRFToken, String rvAdminCsrf, String rvAdminSession }) async
    test('test adminTestProviderAdminApiAiProvidersProviderTestPost', () async {
      // TODO
    });

    // Admin Ticket Detail
    //
    //Future<BuiltMap<String, JsonObject?>> adminTicketDetailAdminApiTicketsTicketIdGet(String ticketId, { String rvAdminSession }) async
    test('test adminTicketDetailAdminApiTicketsTicketIdGet', () async {
      // TODO
    });

    // Admin Ticket Sections
    //
    //Future<BuiltMap<String, JsonObject?>> adminTicketSectionsAdminApiTicketsSectionsGet({ String rvAdminSession }) async
    test('test adminTicketSectionsAdminApiTicketsSectionsGet', () async {
      // TODO
    });

    // Admin Toggle Ai Global
    //
    //Future<BuiltMap<String, JsonObject?>> adminToggleAiGlobalAdminApiAiGlobalPost(ReasonToggleBody reasonToggleBody, { String xCSRFToken, String rvAdminCsrf, String rvAdminSession }) async
    test('test adminToggleAiGlobalAdminApiAiGlobalPost', () async {
      // TODO
    });

    // Admin Toggle Provider
    //
    //Future<BuiltMap<String, JsonObject?>> adminToggleProviderAdminApiAiProvidersProviderPost(String provider, ReasonToggleBody reasonToggleBody, { String xCSRFToken, String rvAdminCsrf, String rvAdminSession }) async
    test('test adminToggleProviderAdminApiAiProvidersProviderPost', () async {
      // TODO
    });

    // Admin Update Plan
    //
    //Future<BuiltMap<String, JsonObject?>> adminUpdatePlanAdminApiPlansCodePut(String code, PlanUpdateBody planUpdateBody, { String xCSRFToken, String rvAdminCsrf, String rvAdminSession }) async
    test('test adminUpdatePlanAdminApiPlansCodePut', () async {
      // TODO
    });

    // Admin Update Route
    //
    //Future<BuiltMap<String, JsonObject?>> adminUpdateRouteAdminApiAiRoutesTaskPut(String task, RouteEditBody routeEditBody, { String xCSRFToken, String rvAdminCsrf, String rvAdminSession }) async
    test('test adminUpdateRouteAdminApiAiRoutesTaskPut', () async {
      // TODO
    });

    // Admin User Profile
    //
    //Future<BuiltMap<String, JsonObject?>> adminUserProfileAdminApiUsersUserIdGet(String userId, { String rvAdminSession }) async
    test('test adminUserProfileAdminApiUsersUserIdGet', () async {
      // TODO
    });

  });
}
