# reelvani_api.api.AdminAiApi

## Load the API package
```dart
import 'package:reelvani_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**getAdminAiDashboardV1AdminAiDashboardGet**](AdminAiApi.md#getadminaidashboardv1adminaidashboardget) | **GET** /v1/admin/ai/dashboard | Get Admin Ai Dashboard
[**listProvidersV1AdminAiProvidersGet**](AdminAiApi.md#listprovidersv1adminaiprovidersget) | **GET** /v1/admin/ai/providers | List Providers
[**listRoutesV1AdminAiRoutesGet**](AdminAiApi.md#listroutesv1adminairoutesget) | **GET** /v1/admin/ai/routes | List Routes
[**setGlobalKillSwitchV1AdminAiKillSwitchPut**](AdminAiApi.md#setglobalkillswitchv1adminaikillswitchput) | **PUT** /v1/admin/ai/kill-switch | Set Global Kill Switch
[**testProviderConnectionV1AdminAiProvidersProviderTestPost**](AdminAiApi.md#testproviderconnectionv1adminaiprovidersprovidertestpost) | **POST** /v1/admin/ai/providers/{provider}/test | Test Provider Connection
[**toggleProviderV1AdminAiProvidersProviderPut**](AdminAiApi.md#toggleproviderv1adminaiprovidersproviderput) | **PUT** /v1/admin/ai/providers/{provider} | Toggle Provider
[**updateRouteV1AdminAiRoutesTaskPut**](AdminAiApi.md#updateroutev1adminairoutestaskput) | **PUT** /v1/admin/ai/routes/{task} | Update Route


# **getAdminAiDashboardV1AdminAiDashboardGet**
> AdminDashboardResponse getAdminAiDashboardV1AdminAiDashboardGet(xAdminUserId)

Get Admin Ai Dashboard

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getAdminAiApi();
final String xAdminUserId = xAdminUserId_example; // String | 

try {
    final response = api.getAdminAiDashboardV1AdminAiDashboardGet(xAdminUserId);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminAiApi->getAdminAiDashboardV1AdminAiDashboardGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **xAdminUserId** | **String**|  | [optional] 

### Return type

[**AdminDashboardResponse**](AdminDashboardResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listProvidersV1AdminAiProvidersGet**
> BuiltList<ProviderStatusItem> listProvidersV1AdminAiProvidersGet(xAdminUserId)

List Providers

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getAdminAiApi();
final String xAdminUserId = xAdminUserId_example; // String | 

try {
    final response = api.listProvidersV1AdminAiProvidersGet(xAdminUserId);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminAiApi->listProvidersV1AdminAiProvidersGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **xAdminUserId** | **String**|  | [optional] 

### Return type

[**BuiltList&lt;ProviderStatusItem&gt;**](ProviderStatusItem.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listRoutesV1AdminAiRoutesGet**
> BuiltList<RouteItem> listRoutesV1AdminAiRoutesGet(xAdminUserId)

List Routes

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getAdminAiApi();
final String xAdminUserId = xAdminUserId_example; // String | 

try {
    final response = api.listRoutesV1AdminAiRoutesGet(xAdminUserId);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminAiApi->listRoutesV1AdminAiRoutesGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **xAdminUserId** | **String**|  | [optional] 

### Return type

[**BuiltList&lt;RouteItem&gt;**](RouteItem.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **setGlobalKillSwitchV1AdminAiKillSwitchPut**
> KillSwitchResponse setGlobalKillSwitchV1AdminAiKillSwitchPut(killSwitchBody, xCSRFToken, xAdminUserId, adminCsrf)

Set Global Kill Switch

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getAdminAiApi();
final KillSwitchBody killSwitchBody = ; // KillSwitchBody | 
final String xCSRFToken = xCSRFToken_example; // String | 
final String xAdminUserId = xAdminUserId_example; // String | 
final String adminCsrf = adminCsrf_example; // String | 

try {
    final response = api.setGlobalKillSwitchV1AdminAiKillSwitchPut(killSwitchBody, xCSRFToken, xAdminUserId, adminCsrf);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminAiApi->setGlobalKillSwitchV1AdminAiKillSwitchPut: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **killSwitchBody** | [**KillSwitchBody**](KillSwitchBody.md)|  | 
 **xCSRFToken** | **String**|  | [optional] 
 **xAdminUserId** | **String**|  | [optional] 
 **adminCsrf** | **String**|  | [optional] 

### Return type

[**KillSwitchResponse**](KillSwitchResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **testProviderConnectionV1AdminAiProvidersProviderTestPost**
> ProviderTestResponse testProviderConnectionV1AdminAiProvidersProviderTestPost(provider, xCSRFToken, xAdminUserId, adminCsrf)

Test Provider Connection

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getAdminAiApi();
final String provider = provider_example; // String | 
final String xCSRFToken = xCSRFToken_example; // String | 
final String xAdminUserId = xAdminUserId_example; // String | 
final String adminCsrf = adminCsrf_example; // String | 

try {
    final response = api.testProviderConnectionV1AdminAiProvidersProviderTestPost(provider, xCSRFToken, xAdminUserId, adminCsrf);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminAiApi->testProviderConnectionV1AdminAiProvidersProviderTestPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **provider** | **String**|  | 
 **xCSRFToken** | **String**|  | [optional] 
 **xAdminUserId** | **String**|  | [optional] 
 **adminCsrf** | **String**|  | [optional] 

### Return type

[**ProviderTestResponse**](ProviderTestResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **toggleProviderV1AdminAiProvidersProviderPut**
> ProviderStatusItem toggleProviderV1AdminAiProvidersProviderPut(provider, providerToggleBody, xCSRFToken, xAdminUserId, adminCsrf)

Toggle Provider

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getAdminAiApi();
final String provider = provider_example; // String | 
final ProviderToggleBody providerToggleBody = ; // ProviderToggleBody | 
final String xCSRFToken = xCSRFToken_example; // String | 
final String xAdminUserId = xAdminUserId_example; // String | 
final String adminCsrf = adminCsrf_example; // String | 

try {
    final response = api.toggleProviderV1AdminAiProvidersProviderPut(provider, providerToggleBody, xCSRFToken, xAdminUserId, adminCsrf);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminAiApi->toggleProviderV1AdminAiProvidersProviderPut: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **provider** | **String**|  | 
 **providerToggleBody** | [**ProviderToggleBody**](ProviderToggleBody.md)|  | 
 **xCSRFToken** | **String**|  | [optional] 
 **xAdminUserId** | **String**|  | [optional] 
 **adminCsrf** | **String**|  | [optional] 

### Return type

[**ProviderStatusItem**](ProviderStatusItem.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateRouteV1AdminAiRoutesTaskPut**
> RouteItem updateRouteV1AdminAiRoutesTaskPut(task, routeUpdateBody, xCSRFToken, xAdminUserId, adminCsrf)

Update Route

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getAdminAiApi();
final String task = task_example; // String | 
final RouteUpdateBody routeUpdateBody = ; // RouteUpdateBody | 
final String xCSRFToken = xCSRFToken_example; // String | 
final String xAdminUserId = xAdminUserId_example; // String | 
final String adminCsrf = adminCsrf_example; // String | 

try {
    final response = api.updateRouteV1AdminAiRoutesTaskPut(task, routeUpdateBody, xCSRFToken, xAdminUserId, adminCsrf);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminAiApi->updateRouteV1AdminAiRoutesTaskPut: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **task** | **String**|  | 
 **routeUpdateBody** | [**RouteUpdateBody**](RouteUpdateBody.md)|  | 
 **xCSRFToken** | **String**|  | [optional] 
 **xAdminUserId** | **String**|  | [optional] 
 **adminCsrf** | **String**|  | [optional] 

### Return type

[**RouteItem**](RouteItem.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

