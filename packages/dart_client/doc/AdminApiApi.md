# reelvani_api.api.AdminApiApi

## Load the API package
```dart
import 'package:reelvani_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**adminAiControlAdminApiAiGet**](AdminApiApi.md#adminaicontroladminapiaiget) | **GET** /admin-api/ai | Admin Ai Control
[**adminAiUsageAdminApiAiUsageGet**](AdminApiApi.md#adminaiusageadminapiaiusageget) | **GET** /admin-api/ai/usage | Admin Ai Usage
[**adminChangeSubscriptionPlanAdminApiSubscriptionsSubIdChangePlanPost**](AdminApiApi.md#adminchangesubscriptionplanadminapisubscriptionssubidchangeplanpost) | **POST** /admin-api/subscriptions/{sub_id}/change-plan | Admin Change Subscription Plan
[**adminCreatePolicyRuleAdminApiPolicyRulesPost**](AdminApiApi.md#admincreatepolicyruleadminapipolicyrulespost) | **POST** /admin-api/policy-rules | Admin Create Policy Rule
[**adminExportWaitlistCsvAdminApiWaitlistExportCsvGet**](AdminApiApi.md#adminexportwaitlistcsvadminapiwaitlistexportcsvget) | **GET** /admin-api/waitlist/export.csv | Admin Export Waitlist Csv
[**adminGetSettingsAdminApiSettingsGet**](AdminApiApi.md#admingetsettingsadminapisettingsget) | **GET** /admin-api/settings | Admin Get Settings
[**adminListAuditLogAdminApiAuditLogGet**](AdminApiApi.md#adminlistauditlogadminapiauditlogget) | **GET** /admin-api/audit-log | Admin List Audit Log
[**adminListJobsAdminApiJobsGet**](AdminApiApi.md#adminlistjobsadminapijobsget) | **GET** /admin-api/jobs | Admin List Jobs
[**adminListPlansAdminApiPlansGet**](AdminApiApi.md#adminlistplansadminapiplansget) | **GET** /admin-api/plans | Admin List Plans
[**adminListPolicyRulesAdminApiPolicyRulesGet**](AdminApiApi.md#adminlistpolicyrulesadminapipolicyrulesget) | **GET** /admin-api/policy-rules | Admin List Policy Rules
[**adminListSubscriptionsAdminApiSubscriptionsGet**](AdminApiApi.md#adminlistsubscriptionsadminapisubscriptionsget) | **GET** /admin-api/subscriptions | Admin List Subscriptions
[**adminListTicketsAdminApiTicketsGet**](AdminApiApi.md#adminlistticketsadminapiticketsget) | **GET** /admin-api/tickets | Admin List Tickets
[**adminListUsersAdminApiUsersGet**](AdminApiApi.md#adminlistusersadminapiusersget) | **GET** /admin-api/users | Admin List Users
[**adminListWaitlistAdminApiWaitlistGet**](AdminApiApi.md#adminlistwaitlistadminapiwaitlistget) | **GET** /admin-api/waitlist | Admin List Waitlist
[**adminLoginAdminApiAuthLoginPost**](AdminApiApi.md#adminloginadminapiauthloginpost) | **POST** /admin-api/auth/login | Admin Login
[**adminLogoutAdminApiAuthLogoutPost**](AdminApiApi.md#adminlogoutadminapiauthlogoutpost) | **POST** /admin-api/auth/logout | Admin Logout
[**adminMeAdminApiAuthMeGet**](AdminApiApi.md#adminmeadminapiauthmeget) | **GET** /admin-api/auth/me | Admin Me
[**adminOverviewAdminApiOverviewGet**](AdminApiApi.md#adminoverviewadminapioverviewget) | **GET** /admin-api/overview | Admin Overview
[**adminRefundSubscriptionAdminApiSubscriptionsSubIdRefundPost**](AdminApiApi.md#adminrefundsubscriptionadminapisubscriptionssubidrefundpost) | **POST** /admin-api/subscriptions/{sub_id}/refund | Admin Refund Subscription
[**adminReplyTicketAdminApiTicketsTicketIdRepliesPost**](AdminApiApi.md#adminreplyticketadminapiticketsticketidrepliespost) | **POST** /admin-api/tickets/{ticket_id}/replies | Admin Reply Ticket
[**adminResolveTicketAdminApiTicketsTicketIdResolvePost**](AdminApiApi.md#adminresolveticketadminapiticketsticketidresolvepost) | **POST** /admin-api/tickets/{ticket_id}/resolve | Admin Resolve Ticket
[**adminSetFlagAdminApiSettingsFlagsKeyPut**](AdminApiApi.md#adminsetflagadminapisettingsflagskeyput) | **PUT** /admin-api/settings/flags/{key} | Admin Set Flag
[**adminSuspendUserAdminApiUsersUserIdSuspendPost**](AdminApiApi.md#adminsuspenduseradminapiusersuseridsuspendpost) | **POST** /admin-api/users/{user_id}/suspend | Admin Suspend User
[**adminSystemHealthAdminApiSystemHealthGet**](AdminApiApi.md#adminsystemhealthadminapisystemhealthget) | **GET** /admin-api/system-health | Admin System Health
[**adminTestProviderAdminApiAiProvidersProviderTestPost**](AdminApiApi.md#admintestprovideradminapiaiprovidersprovidertestpost) | **POST** /admin-api/ai/providers/{provider}/test | Admin Test Provider
[**adminTicketDetailAdminApiTicketsTicketIdGet**](AdminApiApi.md#adminticketdetailadminapiticketsticketidget) | **GET** /admin-api/tickets/{ticket_id} | Admin Ticket Detail
[**adminTicketSectionsAdminApiTicketsSectionsGet**](AdminApiApi.md#adminticketsectionsadminapiticketssectionsget) | **GET** /admin-api/tickets/sections | Admin Ticket Sections
[**adminToggleAiGlobalAdminApiAiGlobalPost**](AdminApiApi.md#admintoggleaiglobaladminapiaiglobalpost) | **POST** /admin-api/ai/global | Admin Toggle Ai Global
[**adminToggleProviderAdminApiAiProvidersProviderPost**](AdminApiApi.md#admintoggleprovideradminapiaiprovidersproviderpost) | **POST** /admin-api/ai/providers/{provider} | Admin Toggle Provider
[**adminUpdatePlanAdminApiPlansCodePut**](AdminApiApi.md#adminupdateplanadminapiplanscodeput) | **PUT** /admin-api/plans/{code} | Admin Update Plan
[**adminUpdateRouteAdminApiAiRoutesTaskPut**](AdminApiApi.md#adminupdaterouteadminapiairoutestaskput) | **PUT** /admin-api/ai/routes/{task} | Admin Update Route
[**adminUserProfileAdminApiUsersUserIdGet**](AdminApiApi.md#adminuserprofileadminapiusersuseridget) | **GET** /admin-api/users/{user_id} | Admin User Profile


# **adminAiControlAdminApiAiGet**
> BuiltMap<String, JsonObject?> adminAiControlAdminApiAiGet(rvAdminSession)

Admin Ai Control

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getAdminApiApi();
final String rvAdminSession = rvAdminSession_example; // String | 

try {
    final response = api.adminAiControlAdminApiAiGet(rvAdminSession);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminApiApi->adminAiControlAdminApiAiGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **rvAdminSession** | **String**|  | [optional] 

### Return type

[**BuiltMap&lt;String, JsonObject?&gt;**](JsonObject.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminAiUsageAdminApiAiUsageGet**
> BuiltMap<String, JsonObject?> adminAiUsageAdminApiAiUsageGet(limit, rvAdminSession)

Admin Ai Usage

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getAdminApiApi();
final int limit = 56; // int | 
final String rvAdminSession = rvAdminSession_example; // String | 

try {
    final response = api.adminAiUsageAdminApiAiUsageGet(limit, rvAdminSession);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminApiApi->adminAiUsageAdminApiAiUsageGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **limit** | **int**|  | [optional] [default to 20]
 **rvAdminSession** | **String**|  | [optional] 

### Return type

[**BuiltMap&lt;String, JsonObject?&gt;**](JsonObject.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminChangeSubscriptionPlanAdminApiSubscriptionsSubIdChangePlanPost**
> BuiltMap<String, JsonObject?> adminChangeSubscriptionPlanAdminApiSubscriptionsSubIdChangePlanPost(subId, planChangeBody, xCSRFToken, rvAdminCsrf, rvAdminSession)

Admin Change Subscription Plan

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getAdminApiApi();
final String subId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final PlanChangeBody planChangeBody = ; // PlanChangeBody | 
final String xCSRFToken = xCSRFToken_example; // String | 
final String rvAdminCsrf = rvAdminCsrf_example; // String | 
final String rvAdminSession = rvAdminSession_example; // String | 

try {
    final response = api.adminChangeSubscriptionPlanAdminApiSubscriptionsSubIdChangePlanPost(subId, planChangeBody, xCSRFToken, rvAdminCsrf, rvAdminSession);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminApiApi->adminChangeSubscriptionPlanAdminApiSubscriptionsSubIdChangePlanPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **subId** | **String**|  | 
 **planChangeBody** | [**PlanChangeBody**](PlanChangeBody.md)|  | 
 **xCSRFToken** | **String**|  | [optional] 
 **rvAdminCsrf** | **String**|  | [optional] 
 **rvAdminSession** | **String**|  | [optional] 

### Return type

[**BuiltMap&lt;String, JsonObject?&gt;**](JsonObject.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminCreatePolicyRuleAdminApiPolicyRulesPost**
> BuiltMap<String, JsonObject?> adminCreatePolicyRuleAdminApiPolicyRulesPost(policyRuleBody, xCSRFToken, rvAdminCsrf, rvAdminSession)

Admin Create Policy Rule

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getAdminApiApi();
final PolicyRuleBody policyRuleBody = ; // PolicyRuleBody | 
final String xCSRFToken = xCSRFToken_example; // String | 
final String rvAdminCsrf = rvAdminCsrf_example; // String | 
final String rvAdminSession = rvAdminSession_example; // String | 

try {
    final response = api.adminCreatePolicyRuleAdminApiPolicyRulesPost(policyRuleBody, xCSRFToken, rvAdminCsrf, rvAdminSession);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminApiApi->adminCreatePolicyRuleAdminApiPolicyRulesPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **policyRuleBody** | [**PolicyRuleBody**](PolicyRuleBody.md)|  | 
 **xCSRFToken** | **String**|  | [optional] 
 **rvAdminCsrf** | **String**|  | [optional] 
 **rvAdminSession** | **String**|  | [optional] 

### Return type

[**BuiltMap&lt;String, JsonObject?&gt;**](JsonObject.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminExportWaitlistCsvAdminApiWaitlistExportCsvGet**
> JsonObject adminExportWaitlistCsvAdminApiWaitlistExportCsvGet(rvAdminSession)

Admin Export Waitlist Csv

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getAdminApiApi();
final String rvAdminSession = rvAdminSession_example; // String | 

try {
    final response = api.adminExportWaitlistCsvAdminApiWaitlistExportCsvGet(rvAdminSession);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminApiApi->adminExportWaitlistCsvAdminApiWaitlistExportCsvGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **rvAdminSession** | **String**|  | [optional] 

### Return type

[**JsonObject**](JsonObject.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminGetSettingsAdminApiSettingsGet**
> BuiltMap<String, JsonObject?> adminGetSettingsAdminApiSettingsGet(rvAdminSession)

Admin Get Settings

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getAdminApiApi();
final String rvAdminSession = rvAdminSession_example; // String | 

try {
    final response = api.adminGetSettingsAdminApiSettingsGet(rvAdminSession);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminApiApi->adminGetSettingsAdminApiSettingsGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **rvAdminSession** | **String**|  | [optional] 

### Return type

[**BuiltMap&lt;String, JsonObject?&gt;**](JsonObject.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminListAuditLogAdminApiAuditLogGet**
> BuiltMap<String, JsonObject?> adminListAuditLogAdminApiAuditLogGet(limit, rvAdminSession)

Admin List Audit Log

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getAdminApiApi();
final int limit = 56; // int | 
final String rvAdminSession = rvAdminSession_example; // String | 

try {
    final response = api.adminListAuditLogAdminApiAuditLogGet(limit, rvAdminSession);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminApiApi->adminListAuditLogAdminApiAuditLogGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **limit** | **int**|  | [optional] [default to 20]
 **rvAdminSession** | **String**|  | [optional] 

### Return type

[**BuiltMap&lt;String, JsonObject?&gt;**](JsonObject.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminListJobsAdminApiJobsGet**
> BuiltMap<String, JsonObject?> adminListJobsAdminApiJobsGet(limit, rvAdminSession)

Admin List Jobs

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getAdminApiApi();
final int limit = 56; // int | 
final String rvAdminSession = rvAdminSession_example; // String | 

try {
    final response = api.adminListJobsAdminApiJobsGet(limit, rvAdminSession);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminApiApi->adminListJobsAdminApiJobsGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **limit** | **int**|  | [optional] [default to 20]
 **rvAdminSession** | **String**|  | [optional] 

### Return type

[**BuiltMap&lt;String, JsonObject?&gt;**](JsonObject.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminListPlansAdminApiPlansGet**
> BuiltMap<String, JsonObject?> adminListPlansAdminApiPlansGet(rvAdminSession)

Admin List Plans

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getAdminApiApi();
final String rvAdminSession = rvAdminSession_example; // String | 

try {
    final response = api.adminListPlansAdminApiPlansGet(rvAdminSession);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminApiApi->adminListPlansAdminApiPlansGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **rvAdminSession** | **String**|  | [optional] 

### Return type

[**BuiltMap&lt;String, JsonObject?&gt;**](JsonObject.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminListPolicyRulesAdminApiPolicyRulesGet**
> BuiltMap<String, JsonObject?> adminListPolicyRulesAdminApiPolicyRulesGet(limit, rvAdminSession)

Admin List Policy Rules

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getAdminApiApi();
final int limit = 56; // int | 
final String rvAdminSession = rvAdminSession_example; // String | 

try {
    final response = api.adminListPolicyRulesAdminApiPolicyRulesGet(limit, rvAdminSession);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminApiApi->adminListPolicyRulesAdminApiPolicyRulesGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **limit** | **int**|  | [optional] [default to 20]
 **rvAdminSession** | **String**|  | [optional] 

### Return type

[**BuiltMap&lt;String, JsonObject?&gt;**](JsonObject.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminListSubscriptionsAdminApiSubscriptionsGet**
> BuiltMap<String, JsonObject?> adminListSubscriptionsAdminApiSubscriptionsGet(limit, rvAdminSession)

Admin List Subscriptions

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getAdminApiApi();
final int limit = 56; // int | 
final String rvAdminSession = rvAdminSession_example; // String | 

try {
    final response = api.adminListSubscriptionsAdminApiSubscriptionsGet(limit, rvAdminSession);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminApiApi->adminListSubscriptionsAdminApiSubscriptionsGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **limit** | **int**|  | [optional] [default to 20]
 **rvAdminSession** | **String**|  | [optional] 

### Return type

[**BuiltMap&lt;String, JsonObject?&gt;**](JsonObject.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminListTicketsAdminApiTicketsGet**
> BuiltMap<String, JsonObject?> adminListTicketsAdminApiTicketsGet(limit, status, rvAdminSession)

Admin List Tickets

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getAdminApiApi();
final int limit = 56; // int | 
final String status = status_example; // String | 
final String rvAdminSession = rvAdminSession_example; // String | 

try {
    final response = api.adminListTicketsAdminApiTicketsGet(limit, status, rvAdminSession);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminApiApi->adminListTicketsAdminApiTicketsGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **limit** | **int**|  | [optional] [default to 20]
 **status** | **String**|  | [optional] 
 **rvAdminSession** | **String**|  | [optional] 

### Return type

[**BuiltMap&lt;String, JsonObject?&gt;**](JsonObject.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminListUsersAdminApiUsersGet**
> BuiltMap<String, JsonObject?> adminListUsersAdminApiUsersGet(limit, rvAdminSession)

Admin List Users

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getAdminApiApi();
final int limit = 56; // int | 
final String rvAdminSession = rvAdminSession_example; // String | 

try {
    final response = api.adminListUsersAdminApiUsersGet(limit, rvAdminSession);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminApiApi->adminListUsersAdminApiUsersGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **limit** | **int**|  | [optional] [default to 20]
 **rvAdminSession** | **String**|  | [optional] 

### Return type

[**BuiltMap&lt;String, JsonObject?&gt;**](JsonObject.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminListWaitlistAdminApiWaitlistGet**
> BuiltMap<String, JsonObject?> adminListWaitlistAdminApiWaitlistGet(limit, offset, rvAdminSession)

Admin List Waitlist

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getAdminApiApi();
final int limit = 56; // int | 
final int offset = 56; // int | 
final String rvAdminSession = rvAdminSession_example; // String | 

try {
    final response = api.adminListWaitlistAdminApiWaitlistGet(limit, offset, rvAdminSession);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminApiApi->adminListWaitlistAdminApiWaitlistGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **limit** | **int**|  | [optional] [default to 20]
 **offset** | **int**|  | [optional] [default to 0]
 **rvAdminSession** | **String**|  | [optional] 

### Return type

[**BuiltMap&lt;String, JsonObject?&gt;**](JsonObject.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminLoginAdminApiAuthLoginPost**
> BuiltMap<String, JsonObject?> adminLoginAdminApiAuthLoginPost(adminLoginBody)

Admin Login

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getAdminApiApi();
final AdminLoginBody adminLoginBody = ; // AdminLoginBody | 

try {
    final response = api.adminLoginAdminApiAuthLoginPost(adminLoginBody);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminApiApi->adminLoginAdminApiAuthLoginPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **adminLoginBody** | [**AdminLoginBody**](AdminLoginBody.md)|  | 

### Return type

[**BuiltMap&lt;String, JsonObject?&gt;**](JsonObject.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminLogoutAdminApiAuthLogoutPost**
> BuiltMap<String, String?> adminLogoutAdminApiAuthLogoutPost(rvAdminSession)

Admin Logout

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getAdminApiApi();
final String rvAdminSession = rvAdminSession_example; // String | 

try {
    final response = api.adminLogoutAdminApiAuthLogoutPost(rvAdminSession);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminApiApi->adminLogoutAdminApiAuthLogoutPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **rvAdminSession** | **String**|  | [optional] 

### Return type

**BuiltMap&lt;String, String?&gt;**

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminMeAdminApiAuthMeGet**
> BuiltMap<String, JsonObject?> adminMeAdminApiAuthMeGet(rvAdminSession)

Admin Me

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getAdminApiApi();
final String rvAdminSession = rvAdminSession_example; // String | 

try {
    final response = api.adminMeAdminApiAuthMeGet(rvAdminSession);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminApiApi->adminMeAdminApiAuthMeGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **rvAdminSession** | **String**|  | [optional] 

### Return type

[**BuiltMap&lt;String, JsonObject?&gt;**](JsonObject.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminOverviewAdminApiOverviewGet**
> BuiltMap<String, JsonObject?> adminOverviewAdminApiOverviewGet(rvAdminSession)

Admin Overview

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getAdminApiApi();
final String rvAdminSession = rvAdminSession_example; // String | 

try {
    final response = api.adminOverviewAdminApiOverviewGet(rvAdminSession);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminApiApi->adminOverviewAdminApiOverviewGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **rvAdminSession** | **String**|  | [optional] 

### Return type

[**BuiltMap&lt;String, JsonObject?&gt;**](JsonObject.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminRefundSubscriptionAdminApiSubscriptionsSubIdRefundPost**
> BuiltMap<String, JsonObject?> adminRefundSubscriptionAdminApiSubscriptionsSubIdRefundPost(subId, reasonOnlyBody, xCSRFToken, rvAdminCsrf, rvAdminSession)

Admin Refund Subscription

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getAdminApiApi();
final String subId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final ReasonOnlyBody reasonOnlyBody = ; // ReasonOnlyBody | 
final String xCSRFToken = xCSRFToken_example; // String | 
final String rvAdminCsrf = rvAdminCsrf_example; // String | 
final String rvAdminSession = rvAdminSession_example; // String | 

try {
    final response = api.adminRefundSubscriptionAdminApiSubscriptionsSubIdRefundPost(subId, reasonOnlyBody, xCSRFToken, rvAdminCsrf, rvAdminSession);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminApiApi->adminRefundSubscriptionAdminApiSubscriptionsSubIdRefundPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **subId** | **String**|  | 
 **reasonOnlyBody** | [**ReasonOnlyBody**](ReasonOnlyBody.md)|  | 
 **xCSRFToken** | **String**|  | [optional] 
 **rvAdminCsrf** | **String**|  | [optional] 
 **rvAdminSession** | **String**|  | [optional] 

### Return type

[**BuiltMap&lt;String, JsonObject?&gt;**](JsonObject.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminReplyTicketAdminApiTicketsTicketIdRepliesPost**
> BuiltMap<String, JsonObject?> adminReplyTicketAdminApiTicketsTicketIdRepliesPost(ticketId, adminTicketReplyBody, xCSRFToken, rvAdminCsrf, rvAdminSession)

Admin Reply Ticket

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getAdminApiApi();
final String ticketId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final AdminTicketReplyBody adminTicketReplyBody = ; // AdminTicketReplyBody | 
final String xCSRFToken = xCSRFToken_example; // String | 
final String rvAdminCsrf = rvAdminCsrf_example; // String | 
final String rvAdminSession = rvAdminSession_example; // String | 

try {
    final response = api.adminReplyTicketAdminApiTicketsTicketIdRepliesPost(ticketId, adminTicketReplyBody, xCSRFToken, rvAdminCsrf, rvAdminSession);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminApiApi->adminReplyTicketAdminApiTicketsTicketIdRepliesPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **ticketId** | **String**|  | 
 **adminTicketReplyBody** | [**AdminTicketReplyBody**](AdminTicketReplyBody.md)|  | 
 **xCSRFToken** | **String**|  | [optional] 
 **rvAdminCsrf** | **String**|  | [optional] 
 **rvAdminSession** | **String**|  | [optional] 

### Return type

[**BuiltMap&lt;String, JsonObject?&gt;**](JsonObject.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminResolveTicketAdminApiTicketsTicketIdResolvePost**
> BuiltMap<String, JsonObject?> adminResolveTicketAdminApiTicketsTicketIdResolvePost(ticketId, xCSRFToken, rvAdminCsrf, rvAdminSession)

Admin Resolve Ticket

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getAdminApiApi();
final String ticketId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String xCSRFToken = xCSRFToken_example; // String | 
final String rvAdminCsrf = rvAdminCsrf_example; // String | 
final String rvAdminSession = rvAdminSession_example; // String | 

try {
    final response = api.adminResolveTicketAdminApiTicketsTicketIdResolvePost(ticketId, xCSRFToken, rvAdminCsrf, rvAdminSession);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminApiApi->adminResolveTicketAdminApiTicketsTicketIdResolvePost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **ticketId** | **String**|  | 
 **xCSRFToken** | **String**|  | [optional] 
 **rvAdminCsrf** | **String**|  | [optional] 
 **rvAdminSession** | **String**|  | [optional] 

### Return type

[**BuiltMap&lt;String, JsonObject?&gt;**](JsonObject.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminSetFlagAdminApiSettingsFlagsKeyPut**
> BuiltMap<String, JsonObject?> adminSetFlagAdminApiSettingsFlagsKeyPut(key, reasonToggleBody, xCSRFToken, rvAdminCsrf, rvAdminSession)

Admin Set Flag

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getAdminApiApi();
final String key = key_example; // String | 
final ReasonToggleBody reasonToggleBody = ; // ReasonToggleBody | 
final String xCSRFToken = xCSRFToken_example; // String | 
final String rvAdminCsrf = rvAdminCsrf_example; // String | 
final String rvAdminSession = rvAdminSession_example; // String | 

try {
    final response = api.adminSetFlagAdminApiSettingsFlagsKeyPut(key, reasonToggleBody, xCSRFToken, rvAdminCsrf, rvAdminSession);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminApiApi->adminSetFlagAdminApiSettingsFlagsKeyPut: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **key** | **String**|  | 
 **reasonToggleBody** | [**ReasonToggleBody**](ReasonToggleBody.md)|  | 
 **xCSRFToken** | **String**|  | [optional] 
 **rvAdminCsrf** | **String**|  | [optional] 
 **rvAdminSession** | **String**|  | [optional] 

### Return type

[**BuiltMap&lt;String, JsonObject?&gt;**](JsonObject.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminSuspendUserAdminApiUsersUserIdSuspendPost**
> BuiltMap<String, JsonObject?> adminSuspendUserAdminApiUsersUserIdSuspendPost(userId, reasonOnlyBody, xCSRFToken, rvAdminCsrf, rvAdminSession)

Admin Suspend User

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getAdminApiApi();
final String userId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final ReasonOnlyBody reasonOnlyBody = ; // ReasonOnlyBody | 
final String xCSRFToken = xCSRFToken_example; // String | 
final String rvAdminCsrf = rvAdminCsrf_example; // String | 
final String rvAdminSession = rvAdminSession_example; // String | 

try {
    final response = api.adminSuspendUserAdminApiUsersUserIdSuspendPost(userId, reasonOnlyBody, xCSRFToken, rvAdminCsrf, rvAdminSession);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminApiApi->adminSuspendUserAdminApiUsersUserIdSuspendPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **userId** | **String**|  | 
 **reasonOnlyBody** | [**ReasonOnlyBody**](ReasonOnlyBody.md)|  | 
 **xCSRFToken** | **String**|  | [optional] 
 **rvAdminCsrf** | **String**|  | [optional] 
 **rvAdminSession** | **String**|  | [optional] 

### Return type

[**BuiltMap&lt;String, JsonObject?&gt;**](JsonObject.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminSystemHealthAdminApiSystemHealthGet**
> BuiltMap<String, JsonObject?> adminSystemHealthAdminApiSystemHealthGet(rvAdminSession)

Admin System Health

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getAdminApiApi();
final String rvAdminSession = rvAdminSession_example; // String | 

try {
    final response = api.adminSystemHealthAdminApiSystemHealthGet(rvAdminSession);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminApiApi->adminSystemHealthAdminApiSystemHealthGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **rvAdminSession** | **String**|  | [optional] 

### Return type

[**BuiltMap&lt;String, JsonObject?&gt;**](JsonObject.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminTestProviderAdminApiAiProvidersProviderTestPost**
> BuiltMap<String, JsonObject?> adminTestProviderAdminApiAiProvidersProviderTestPost(provider, xCSRFToken, rvAdminCsrf, rvAdminSession)

Admin Test Provider

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getAdminApiApi();
final String provider = provider_example; // String | 
final String xCSRFToken = xCSRFToken_example; // String | 
final String rvAdminCsrf = rvAdminCsrf_example; // String | 
final String rvAdminSession = rvAdminSession_example; // String | 

try {
    final response = api.adminTestProviderAdminApiAiProvidersProviderTestPost(provider, xCSRFToken, rvAdminCsrf, rvAdminSession);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminApiApi->adminTestProviderAdminApiAiProvidersProviderTestPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **provider** | **String**|  | 
 **xCSRFToken** | **String**|  | [optional] 
 **rvAdminCsrf** | **String**|  | [optional] 
 **rvAdminSession** | **String**|  | [optional] 

### Return type

[**BuiltMap&lt;String, JsonObject?&gt;**](JsonObject.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminTicketDetailAdminApiTicketsTicketIdGet**
> BuiltMap<String, JsonObject?> adminTicketDetailAdminApiTicketsTicketIdGet(ticketId, rvAdminSession)

Admin Ticket Detail

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getAdminApiApi();
final String ticketId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String rvAdminSession = rvAdminSession_example; // String | 

try {
    final response = api.adminTicketDetailAdminApiTicketsTicketIdGet(ticketId, rvAdminSession);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminApiApi->adminTicketDetailAdminApiTicketsTicketIdGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **ticketId** | **String**|  | 
 **rvAdminSession** | **String**|  | [optional] 

### Return type

[**BuiltMap&lt;String, JsonObject?&gt;**](JsonObject.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminTicketSectionsAdminApiTicketsSectionsGet**
> BuiltMap<String, JsonObject?> adminTicketSectionsAdminApiTicketsSectionsGet(rvAdminSession)

Admin Ticket Sections

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getAdminApiApi();
final String rvAdminSession = rvAdminSession_example; // String | 

try {
    final response = api.adminTicketSectionsAdminApiTicketsSectionsGet(rvAdminSession);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminApiApi->adminTicketSectionsAdminApiTicketsSectionsGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **rvAdminSession** | **String**|  | [optional] 

### Return type

[**BuiltMap&lt;String, JsonObject?&gt;**](JsonObject.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminToggleAiGlobalAdminApiAiGlobalPost**
> BuiltMap<String, JsonObject?> adminToggleAiGlobalAdminApiAiGlobalPost(reasonToggleBody, xCSRFToken, rvAdminCsrf, rvAdminSession)

Admin Toggle Ai Global

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getAdminApiApi();
final ReasonToggleBody reasonToggleBody = ; // ReasonToggleBody | 
final String xCSRFToken = xCSRFToken_example; // String | 
final String rvAdminCsrf = rvAdminCsrf_example; // String | 
final String rvAdminSession = rvAdminSession_example; // String | 

try {
    final response = api.adminToggleAiGlobalAdminApiAiGlobalPost(reasonToggleBody, xCSRFToken, rvAdminCsrf, rvAdminSession);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminApiApi->adminToggleAiGlobalAdminApiAiGlobalPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **reasonToggleBody** | [**ReasonToggleBody**](ReasonToggleBody.md)|  | 
 **xCSRFToken** | **String**|  | [optional] 
 **rvAdminCsrf** | **String**|  | [optional] 
 **rvAdminSession** | **String**|  | [optional] 

### Return type

[**BuiltMap&lt;String, JsonObject?&gt;**](JsonObject.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminToggleProviderAdminApiAiProvidersProviderPost**
> BuiltMap<String, JsonObject?> adminToggleProviderAdminApiAiProvidersProviderPost(provider, reasonToggleBody, xCSRFToken, rvAdminCsrf, rvAdminSession)

Admin Toggle Provider

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getAdminApiApi();
final String provider = provider_example; // String | 
final ReasonToggleBody reasonToggleBody = ; // ReasonToggleBody | 
final String xCSRFToken = xCSRFToken_example; // String | 
final String rvAdminCsrf = rvAdminCsrf_example; // String | 
final String rvAdminSession = rvAdminSession_example; // String | 

try {
    final response = api.adminToggleProviderAdminApiAiProvidersProviderPost(provider, reasonToggleBody, xCSRFToken, rvAdminCsrf, rvAdminSession);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminApiApi->adminToggleProviderAdminApiAiProvidersProviderPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **provider** | **String**|  | 
 **reasonToggleBody** | [**ReasonToggleBody**](ReasonToggleBody.md)|  | 
 **xCSRFToken** | **String**|  | [optional] 
 **rvAdminCsrf** | **String**|  | [optional] 
 **rvAdminSession** | **String**|  | [optional] 

### Return type

[**BuiltMap&lt;String, JsonObject?&gt;**](JsonObject.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminUpdatePlanAdminApiPlansCodePut**
> BuiltMap<String, JsonObject?> adminUpdatePlanAdminApiPlansCodePut(code, planUpdateBody, xCSRFToken, rvAdminCsrf, rvAdminSession)

Admin Update Plan

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getAdminApiApi();
final String code = code_example; // String | 
final PlanUpdateBody planUpdateBody = ; // PlanUpdateBody | 
final String xCSRFToken = xCSRFToken_example; // String | 
final String rvAdminCsrf = rvAdminCsrf_example; // String | 
final String rvAdminSession = rvAdminSession_example; // String | 

try {
    final response = api.adminUpdatePlanAdminApiPlansCodePut(code, planUpdateBody, xCSRFToken, rvAdminCsrf, rvAdminSession);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminApiApi->adminUpdatePlanAdminApiPlansCodePut: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **code** | **String**|  | 
 **planUpdateBody** | [**PlanUpdateBody**](PlanUpdateBody.md)|  | 
 **xCSRFToken** | **String**|  | [optional] 
 **rvAdminCsrf** | **String**|  | [optional] 
 **rvAdminSession** | **String**|  | [optional] 

### Return type

[**BuiltMap&lt;String, JsonObject?&gt;**](JsonObject.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminUpdateRouteAdminApiAiRoutesTaskPut**
> BuiltMap<String, JsonObject?> adminUpdateRouteAdminApiAiRoutesTaskPut(task, routeEditBody, xCSRFToken, rvAdminCsrf, rvAdminSession)

Admin Update Route

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getAdminApiApi();
final String task = task_example; // String | 
final RouteEditBody routeEditBody = ; // RouteEditBody | 
final String xCSRFToken = xCSRFToken_example; // String | 
final String rvAdminCsrf = rvAdminCsrf_example; // String | 
final String rvAdminSession = rvAdminSession_example; // String | 

try {
    final response = api.adminUpdateRouteAdminApiAiRoutesTaskPut(task, routeEditBody, xCSRFToken, rvAdminCsrf, rvAdminSession);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminApiApi->adminUpdateRouteAdminApiAiRoutesTaskPut: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **task** | **String**|  | 
 **routeEditBody** | [**RouteEditBody**](RouteEditBody.md)|  | 
 **xCSRFToken** | **String**|  | [optional] 
 **rvAdminCsrf** | **String**|  | [optional] 
 **rvAdminSession** | **String**|  | [optional] 

### Return type

[**BuiltMap&lt;String, JsonObject?&gt;**](JsonObject.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminUserProfileAdminApiUsersUserIdGet**
> BuiltMap<String, JsonObject?> adminUserProfileAdminApiUsersUserIdGet(userId, rvAdminSession)

Admin User Profile

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getAdminApiApi();
final String userId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String rvAdminSession = rvAdminSession_example; // String | 

try {
    final response = api.adminUserProfileAdminApiUsersUserIdGet(userId, rvAdminSession);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminApiApi->adminUserProfileAdminApiUsersUserIdGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **userId** | **String**|  | 
 **rvAdminSession** | **String**|  | [optional] 

### Return type

[**BuiltMap&lt;String, JsonObject?&gt;**](JsonObject.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

