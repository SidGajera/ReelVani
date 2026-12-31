# reelvani_api.api.AuthApi

## Load the API package
```dart
import 'package:reelvani_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**authLogoutV1AuthLogoutPost**](AuthApi.md#authlogoutv1authlogoutpost) | **POST** /v1/auth/logout | Revoke refresh token and record logout audit event
[**authRefreshV1AuthRefreshPost**](AuthApi.md#authrefreshv1authrefreshpost) | **POST** /v1/auth/refresh | Rotate refresh token and issue a new 15-minute access JWT
[**getMeV1MeGet**](AuthApi.md#getmev1meget) | **GET** /v1/me | Get signed-in user profile and accessible businesses (supports ETag / If-None-Match)
[**otpRequestV1AuthOtpRequestPost**](AuthApi.md#otprequestv1authotprequestpost) | **POST** /v1/auth/otp/request | Request a 6-digit phone OTP (queued via transactional outbox)
[**otpVerifyV1AuthOtpVerifyPost**](AuthApi.md#otpverifyv1authotpverifypost) | **POST** /v1/auth/otp/verify | Verify a 6-digit phone OTP and issue access + refresh tokens


# **authLogoutV1AuthLogoutPost**
> LogoutResponse authLogoutV1AuthLogoutPost(logoutBody)

Revoke refresh token and record logout audit event

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getAuthApi();
final LogoutBody logoutBody = ; // LogoutBody | 

try {
    final response = api.authLogoutV1AuthLogoutPost(logoutBody);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AuthApi->authLogoutV1AuthLogoutPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **logoutBody** | [**LogoutBody**](LogoutBody.md)|  | 

### Return type

[**LogoutResponse**](LogoutResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **authRefreshV1AuthRefreshPost**
> TokenPairResponse authRefreshV1AuthRefreshPost(refreshBody)

Rotate refresh token and issue a new 15-minute access JWT

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getAuthApi();
final RefreshBody refreshBody = ; // RefreshBody | 

try {
    final response = api.authRefreshV1AuthRefreshPost(refreshBody);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AuthApi->authRefreshV1AuthRefreshPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **refreshBody** | [**RefreshBody**](RefreshBody.md)|  | 

### Return type

[**TokenPairResponse**](TokenPairResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getMeV1MeGet**
> MeResponse getMeV1MeGet(authorization)

Get signed-in user profile and accessible businesses (supports ETag / If-None-Match)

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getAuthApi();
final String authorization = authorization_example; // String | 

try {
    final response = api.getMeV1MeGet(authorization);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AuthApi->getMeV1MeGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **authorization** | **String**|  | [optional] 

### Return type

[**MeResponse**](MeResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **otpRequestV1AuthOtpRequestPost**
> OtpRequestResponse otpRequestV1AuthOtpRequestPost(otpRequestBody)

Request a 6-digit phone OTP (queued via transactional outbox)

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getAuthApi();
final OtpRequestBody otpRequestBody = ; // OtpRequestBody | 

try {
    final response = api.otpRequestV1AuthOtpRequestPost(otpRequestBody);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AuthApi->otpRequestV1AuthOtpRequestPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **otpRequestBody** | [**OtpRequestBody**](OtpRequestBody.md)|  | 

### Return type

[**OtpRequestResponse**](OtpRequestResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **otpVerifyV1AuthOtpVerifyPost**
> TokenPairResponse otpVerifyV1AuthOtpVerifyPost(otpVerifyBody)

Verify a 6-digit phone OTP and issue access + refresh tokens

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getAuthApi();
final OtpVerifyBody otpVerifyBody = ; // OtpVerifyBody | 

try {
    final response = api.otpVerifyV1AuthOtpVerifyPost(otpVerifyBody);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AuthApi->otpVerifyV1AuthOtpVerifyPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **otpVerifyBody** | [**OtpVerifyBody**](OtpVerifyBody.md)|  | 

### Return type

[**TokenPairResponse**](TokenPairResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

