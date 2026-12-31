# reelvani_api.api.OnboardingApi

## Load the API package
```dart
import 'package:reelvani_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**deleteBusinessV1BusinessesBusinessIdDelete**](OnboardingApi.md#deletebusinessv1businessesbusinessiddelete) | **DELETE** /v1/businesses/{business_id} | Archive (soft-delete) a business
[**getBrandMemoryV1BrandMemoryGet**](OnboardingApi.md#getbrandmemoryv1brandmemoryget) | **GET** /v1/brand-memory | Get brand memory for the active business (X-Business-Id)
[**getBusinessesV1BusinessesGet**](OnboardingApi.md#getbusinessesv1businessesget) | **GET** /v1/businesses | List accessible businesses (ETag supported)
[**getMyProfileV1MeProfileGet**](OnboardingApi.md#getmyprofilev1meprofileget) | **GET** /v1/me/profile | Get personal profile
[**postBusinessExportV1BusinessesBusinessIdExportPost**](OnboardingApi.md#postbusinessexportv1businessesbusinessidexportpost) | **POST** /v1/businesses/{business_id}/export | Queue a full portable ZIP export for one business (7-day signed download URL)
[**postBusinessLogoContractV1BusinessesBusinessIdLogoPost**](OnboardingApi.md#postbusinesslogocontractv1businessesbusinessidlogopost) | **POST** /v1/businesses/{business_id}/logo | Create presigned logo upload URL and save WCAG AA brand tint
[**postBusinessV1BusinessesPost**](OnboardingApi.md#postbusinessv1businessespost) | **POST** /v1/businesses | Create a business and seed category default brand memory
[**putBrandMemoryV1BrandMemoryPut**](OnboardingApi.md#putbrandmemoryv1brandmemoryput) | **PUT** /v1/brand-memory | Upsert brand memory entries for the active business (X-Business-Id)
[**putBusinessV1BusinessesBusinessIdPut**](OnboardingApi.md#putbusinessv1businessesbusinessidput) | **PUT** /v1/businesses/{business_id} | Update business details
[**putMyProfileV1MeProfilePut**](OnboardingApi.md#putmyprofilev1meprofileput) | **PUT** /v1/me/profile | Update personal profile


# **deleteBusinessV1BusinessesBusinessIdDelete**
> deleteBusinessV1BusinessesBusinessIdDelete(businessId, authorization)

Archive (soft-delete) a business

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getOnboardingApi();
final String businessId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String authorization = authorization_example; // String | 

try {
    api.deleteBusinessV1BusinessesBusinessIdDelete(businessId, authorization);
} on DioException catch (e) {
    print('Exception when calling OnboardingApi->deleteBusinessV1BusinessesBusinessIdDelete: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **businessId** | **String**|  | 
 **authorization** | **String**|  | [optional] 

### Return type

void (empty response body)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getBrandMemoryV1BrandMemoryGet**
> BrandMemoryListResponse getBrandMemoryV1BrandMemoryGet(xBusinessId, authorization)

Get brand memory for the active business (X-Business-Id)

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getOnboardingApi();
final String xBusinessId = xBusinessId_example; // String | 
final String authorization = authorization_example; // String | 

try {
    final response = api.getBrandMemoryV1BrandMemoryGet(xBusinessId, authorization);
    print(response);
} on DioException catch (e) {
    print('Exception when calling OnboardingApi->getBrandMemoryV1BrandMemoryGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **xBusinessId** | **String**|  | [optional] 
 **authorization** | **String**|  | [optional] 

### Return type

[**BrandMemoryListResponse**](BrandMemoryListResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getBusinessesV1BusinessesGet**
> BusinessListResponse getBusinessesV1BusinessesGet(authorization)

List accessible businesses (ETag supported)

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getOnboardingApi();
final String authorization = authorization_example; // String | 

try {
    final response = api.getBusinessesV1BusinessesGet(authorization);
    print(response);
} on DioException catch (e) {
    print('Exception when calling OnboardingApi->getBusinessesV1BusinessesGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **authorization** | **String**|  | [optional] 

### Return type

[**BusinessListResponse**](BusinessListResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getMyProfileV1MeProfileGet**
> ProfileResponse getMyProfileV1MeProfileGet(authorization)

Get personal profile

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getOnboardingApi();
final String authorization = authorization_example; // String | 

try {
    final response = api.getMyProfileV1MeProfileGet(authorization);
    print(response);
} on DioException catch (e) {
    print('Exception when calling OnboardingApi->getMyProfileV1MeProfileGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **authorization** | **String**|  | [optional] 

### Return type

[**ProfileResponse**](ProfileResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **postBusinessExportV1BusinessesBusinessIdExportPost**
> BusinessExportResponse postBusinessExportV1BusinessesBusinessIdExportPost(businessId, authorization)

Queue a full portable ZIP export for one business (7-day signed download URL)

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getOnboardingApi();
final String businessId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String authorization = authorization_example; // String | 

try {
    final response = api.postBusinessExportV1BusinessesBusinessIdExportPost(businessId, authorization);
    print(response);
} on DioException catch (e) {
    print('Exception when calling OnboardingApi->postBusinessExportV1BusinessesBusinessIdExportPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **businessId** | **String**|  | 
 **authorization** | **String**|  | [optional] 

### Return type

[**BusinessExportResponse**](BusinessExportResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **postBusinessLogoContractV1BusinessesBusinessIdLogoPost**
> LogoUploadContractResponse postBusinessLogoContractV1BusinessesBusinessIdLogoPost(businessId, logoUploadContractBody, authorization)

Create presigned logo upload URL and save WCAG AA brand tint

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getOnboardingApi();
final String businessId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final LogoUploadContractBody logoUploadContractBody = ; // LogoUploadContractBody | 
final String authorization = authorization_example; // String | 

try {
    final response = api.postBusinessLogoContractV1BusinessesBusinessIdLogoPost(businessId, logoUploadContractBody, authorization);
    print(response);
} on DioException catch (e) {
    print('Exception when calling OnboardingApi->postBusinessLogoContractV1BusinessesBusinessIdLogoPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **businessId** | **String**|  | 
 **logoUploadContractBody** | [**LogoUploadContractBody**](LogoUploadContractBody.md)|  | 
 **authorization** | **String**|  | [optional] 

### Return type

[**LogoUploadContractResponse**](LogoUploadContractResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **postBusinessV1BusinessesPost**
> BusinessResponse postBusinessV1BusinessesPost(businessCreateBody, authorization)

Create a business and seed category default brand memory

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getOnboardingApi();
final BusinessCreateBody businessCreateBody = ; // BusinessCreateBody | 
final String authorization = authorization_example; // String | 

try {
    final response = api.postBusinessV1BusinessesPost(businessCreateBody, authorization);
    print(response);
} on DioException catch (e) {
    print('Exception when calling OnboardingApi->postBusinessV1BusinessesPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **businessCreateBody** | [**BusinessCreateBody**](BusinessCreateBody.md)|  | 
 **authorization** | **String**|  | [optional] 

### Return type

[**BusinessResponse**](BusinessResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **putBrandMemoryV1BrandMemoryPut**
> BrandMemoryListResponse putBrandMemoryV1BrandMemoryPut(brandMemoryPutBody, xBusinessId, authorization)

Upsert brand memory entries for the active business (X-Business-Id)

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getOnboardingApi();
final BrandMemoryPutBody brandMemoryPutBody = ; // BrandMemoryPutBody | 
final String xBusinessId = xBusinessId_example; // String | 
final String authorization = authorization_example; // String | 

try {
    final response = api.putBrandMemoryV1BrandMemoryPut(brandMemoryPutBody, xBusinessId, authorization);
    print(response);
} on DioException catch (e) {
    print('Exception when calling OnboardingApi->putBrandMemoryV1BrandMemoryPut: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **brandMemoryPutBody** | [**BrandMemoryPutBody**](BrandMemoryPutBody.md)|  | 
 **xBusinessId** | **String**|  | [optional] 
 **authorization** | **String**|  | [optional] 

### Return type

[**BrandMemoryListResponse**](BrandMemoryListResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **putBusinessV1BusinessesBusinessIdPut**
> BusinessResponse putBusinessV1BusinessesBusinessIdPut(businessId, businessUpdateBody, authorization)

Update business details

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getOnboardingApi();
final String businessId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final BusinessUpdateBody businessUpdateBody = ; // BusinessUpdateBody | 
final String authorization = authorization_example; // String | 

try {
    final response = api.putBusinessV1BusinessesBusinessIdPut(businessId, businessUpdateBody, authorization);
    print(response);
} on DioException catch (e) {
    print('Exception when calling OnboardingApi->putBusinessV1BusinessesBusinessIdPut: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **businessId** | **String**|  | 
 **businessUpdateBody** | [**BusinessUpdateBody**](BusinessUpdateBody.md)|  | 
 **authorization** | **String**|  | [optional] 

### Return type

[**BusinessResponse**](BusinessResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **putMyProfileV1MeProfilePut**
> ProfileResponse putMyProfileV1MeProfilePut(profileUpdateBody, authorization)

Update personal profile

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getOnboardingApi();
final ProfileUpdateBody profileUpdateBody = ; // ProfileUpdateBody | 
final String authorization = authorization_example; // String | 

try {
    final response = api.putMyProfileV1MeProfilePut(profileUpdateBody, authorization);
    print(response);
} on DioException catch (e) {
    print('Exception when calling OnboardingApi->putMyProfileV1MeProfilePut: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **profileUpdateBody** | [**ProfileUpdateBody**](ProfileUpdateBody.md)|  | 
 **authorization** | **String**|  | [optional] 

### Return type

[**ProfileResponse**](ProfileResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

