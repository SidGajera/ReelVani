# reelvani_api.api.PolicyApi

## Load the API package
```dart
import 'package:reelvani_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**getPolicyCheckV1ProjectsProjectIdPolicyCheckGet**](PolicyApi.md#getpolicycheckv1projectsprojectidpolicycheckget) | **GET** /v1/projects/{project_id}/policy-check | Get the latest saved Policy Shield check for a project
[**postPolicyCheckV1ProjectsProjectIdPolicyCheckPost**](PolicyApi.md#postpolicycheckv1projectsprojectidpolicycheckpost) | **POST** /v1/projects/{project_id}/policy-check | Run Policy Shield (music licence, risky claims, blame copy, Face Lock) and save row


# **getPolicyCheckV1ProjectsProjectIdPolicyCheckGet**
> PolicyCheckResponse getPolicyCheckV1ProjectsProjectIdPolicyCheckGet(projectId, xBusinessId, authorization)

Get the latest saved Policy Shield check for a project

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getPolicyApi();
final String projectId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String xBusinessId = xBusinessId_example; // String | 
final String authorization = authorization_example; // String | 

try {
    final response = api.getPolicyCheckV1ProjectsProjectIdPolicyCheckGet(projectId, xBusinessId, authorization);
    print(response);
} on DioException catch (e) {
    print('Exception when calling PolicyApi->getPolicyCheckV1ProjectsProjectIdPolicyCheckGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **projectId** | **String**|  | 
 **xBusinessId** | **String**|  | [optional] 
 **authorization** | **String**|  | [optional] 

### Return type

[**PolicyCheckResponse**](PolicyCheckResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **postPolicyCheckV1ProjectsProjectIdPolicyCheckPost**
> PolicyCheckResponse postPolicyCheckV1ProjectsProjectIdPolicyCheckPost(projectId, policyCheckRequestBody, xBusinessId, authorization)

Run Policy Shield (music licence, risky claims, blame copy, Face Lock) and save row

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getPolicyApi();
final String projectId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final PolicyCheckRequestBody policyCheckRequestBody = ; // PolicyCheckRequestBody | 
final String xBusinessId = xBusinessId_example; // String | 
final String authorization = authorization_example; // String | 

try {
    final response = api.postPolicyCheckV1ProjectsProjectIdPolicyCheckPost(projectId, policyCheckRequestBody, xBusinessId, authorization);
    print(response);
} on DioException catch (e) {
    print('Exception when calling PolicyApi->postPolicyCheckV1ProjectsProjectIdPolicyCheckPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **projectId** | **String**|  | 
 **policyCheckRequestBody** | [**PolicyCheckRequestBody**](PolicyCheckRequestBody.md)|  | 
 **xBusinessId** | **String**|  | [optional] 
 **authorization** | **String**|  | [optional] 

### Return type

[**PolicyCheckResponse**](PolicyCheckResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

