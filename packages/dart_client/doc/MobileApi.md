# reelvani_api.api.MobileApi

## Load the API package
```dart
import 'package:reelvani_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**deleteMyAccountV1MeDelete**](MobileApi.md#deletemyaccountv1medelete) | **DELETE** /v1/me | In-app account deletion: requires OTP re-confirm, starts grace period, revokes sessions
[**deletePushTokenV1MePushTokensDelete**](MobileApi.md#deletepushtokenv1mepushtokensdelete) | **DELETE** /v1/me/push-tokens | Remove a registered push token on logout
[**exportMyDataV1MeExportGet**](MobileApi.md#exportmydatav1meexportget) | **GET** /v1/me/export | DPDP data rights: export signed-in user profile, sessions metadata, and audit history (no secrets)
[**getAppConfigV1AppConfigGet**](MobileApi.md#getappconfigv1appconfigget) | **GET** /v1/app/config | Mobile app version gate and maintenance status
[**listMySessionsV1MeSessionsGet**](MobileApi.md#listmysessionsv1mesessionsget) | **GET** /v1/me/sessions | List active sessions for signed-in user (cursor paginated)
[**logoutAllSessionsV1AuthLogoutAllPost**](MobileApi.md#logoutallsessionsv1authlogoutallpost) | **POST** /v1/auth/logout-all | Revoke all sessions and delete all push tokens for signed-in user
[**registerPushTokenV1MePushTokensPost**](MobileApi.md#registerpushtokenv1mepushtokenspost) | **POST** /v1/me/push-tokens | Register or update FCM push token for the current session
[**revokeMySessionV1MeSessionsSessionIdDelete**](MobileApi.md#revokemysessionv1mesessionssessioniddelete) | **DELETE** /v1/me/sessions/{session_id} | Revoke one session (by row id or family_id) and delete its push tokens


# **deleteMyAccountV1MeDelete**
> DeleteAccountResponse deleteMyAccountV1MeDelete(deleteAccountBody, authorization)

In-app account deletion: requires OTP re-confirm, starts grace period, revokes sessions

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getMobileApi();
final DeleteAccountBody deleteAccountBody = ; // DeleteAccountBody | 
final String authorization = authorization_example; // String | 

try {
    final response = api.deleteMyAccountV1MeDelete(deleteAccountBody, authorization);
    print(response);
} on DioException catch (e) {
    print('Exception when calling MobileApi->deleteMyAccountV1MeDelete: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **deleteAccountBody** | [**DeleteAccountBody**](DeleteAccountBody.md)|  | 
 **authorization** | **String**|  | [optional] 

### Return type

[**DeleteAccountResponse**](DeleteAccountResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deletePushTokenV1MePushTokensDelete**
> deletePushTokenV1MePushTokensDelete(deletePushTokenBody, authorization)

Remove a registered push token on logout

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getMobileApi();
final DeletePushTokenBody deletePushTokenBody = ; // DeletePushTokenBody | 
final String authorization = authorization_example; // String | 

try {
    api.deletePushTokenV1MePushTokensDelete(deletePushTokenBody, authorization);
} on DioException catch (e) {
    print('Exception when calling MobileApi->deletePushTokenV1MePushTokensDelete: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **deletePushTokenBody** | [**DeletePushTokenBody**](DeletePushTokenBody.md)|  | 
 **authorization** | **String**|  | [optional] 

### Return type

void (empty response body)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **exportMyDataV1MeExportGet**
> BuiltMap<String, JsonObject?> exportMyDataV1MeExportGet(authorization)

DPDP data rights: export signed-in user profile, sessions metadata, and audit history (no secrets)

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getMobileApi();
final String authorization = authorization_example; // String | 

try {
    final response = api.exportMyDataV1MeExportGet(authorization);
    print(response);
} on DioException catch (e) {
    print('Exception when calling MobileApi->exportMyDataV1MeExportGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **authorization** | **String**|  | [optional] 

### Return type

[**BuiltMap&lt;String, JsonObject?&gt;**](JsonObject.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getAppConfigV1AppConfigGet**
> AppConfigResponse getAppConfigV1AppConfigGet()

Mobile app version gate and maintenance status

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getMobileApi();

try {
    final response = api.getAppConfigV1AppConfigGet();
    print(response);
} on DioException catch (e) {
    print('Exception when calling MobileApi->getAppConfigV1AppConfigGet: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**AppConfigResponse**](AppConfigResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listMySessionsV1MeSessionsGet**
> SessionsListResponse listMySessionsV1MeSessionsGet(limit, cursor, authorization)

List active sessions for signed-in user (cursor paginated)

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getMobileApi();
final int limit = 56; // int | 
final String cursor = cursor_example; // String | 
final String authorization = authorization_example; // String | 

try {
    final response = api.listMySessionsV1MeSessionsGet(limit, cursor, authorization);
    print(response);
} on DioException catch (e) {
    print('Exception when calling MobileApi->listMySessionsV1MeSessionsGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **limit** | **int**|  | [optional] [default to 20]
 **cursor** | **String**|  | [optional] 
 **authorization** | **String**|  | [optional] 

### Return type

[**SessionsListResponse**](SessionsListResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **logoutAllSessionsV1AuthLogoutAllPost**
> LogoutAllResponse logoutAllSessionsV1AuthLogoutAllPost(authorization)

Revoke all sessions and delete all push tokens for signed-in user

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getMobileApi();
final String authorization = authorization_example; // String | 

try {
    final response = api.logoutAllSessionsV1AuthLogoutAllPost(authorization);
    print(response);
} on DioException catch (e) {
    print('Exception when calling MobileApi->logoutAllSessionsV1AuthLogoutAllPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **authorization** | **String**|  | [optional] 

### Return type

[**LogoutAllResponse**](LogoutAllResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **registerPushTokenV1MePushTokensPost**
> PushTokenResponse registerPushTokenV1MePushTokensPost(pushTokenBody, authorization)

Register or update FCM push token for the current session

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getMobileApi();
final PushTokenBody pushTokenBody = ; // PushTokenBody | 
final String authorization = authorization_example; // String | 

try {
    final response = api.registerPushTokenV1MePushTokensPost(pushTokenBody, authorization);
    print(response);
} on DioException catch (e) {
    print('Exception when calling MobileApi->registerPushTokenV1MePushTokensPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **pushTokenBody** | [**PushTokenBody**](PushTokenBody.md)|  | 
 **authorization** | **String**|  | [optional] 

### Return type

[**PushTokenResponse**](PushTokenResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **revokeMySessionV1MeSessionsSessionIdDelete**
> revokeMySessionV1MeSessionsSessionIdDelete(sessionId, authorization)

Revoke one session (by row id or family_id) and delete its push tokens

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getMobileApi();
final String sessionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String authorization = authorization_example; // String | 

try {
    api.revokeMySessionV1MeSessionsSessionIdDelete(sessionId, authorization);
} on DioException catch (e) {
    print('Exception when calling MobileApi->revokeMySessionV1MeSessionsSessionIdDelete: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **sessionId** | **String**|  | 
 **authorization** | **String**|  | [optional] 

### Return type

void (empty response body)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

