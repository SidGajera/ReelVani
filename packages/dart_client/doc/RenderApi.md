# reelvani_api.api.RenderApi

## Load the API package
```dart
import 'package:reelvani_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**postGenerateV1ProjectsProjectIdGeneratePost**](RenderApi.md#postgeneratev1projectsprojectidgeneratepost) | **POST** /v1/projects/{project_id}/generate | Create render job + per-option outputs (Policy Shield + atomic quota checked first)
[**postRetryFailedOutputsV1JobsJobIdRetryFailedPost**](RenderApi.md#postretryfailedoutputsv1jobsjobidretryfailedpost) | **POST** /v1/jobs/{job_id}/retry-failed | P1-21 partial retry: re-queue only failed render outputs, keeping done ones


# **postGenerateV1ProjectsProjectIdGeneratePost**
> GenerateResponse postGenerateV1ProjectsProjectIdGeneratePost(projectId, generateRequestBody, xBusinessId, authorization)

Create render job + per-option outputs (Policy Shield + atomic quota checked first)

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getRenderApi();
final String projectId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final GenerateRequestBody generateRequestBody = ; // GenerateRequestBody | 
final String xBusinessId = xBusinessId_example; // String | 
final String authorization = authorization_example; // String | 

try {
    final response = api.postGenerateV1ProjectsProjectIdGeneratePost(projectId, generateRequestBody, xBusinessId, authorization);
    print(response);
} on DioException catch (e) {
    print('Exception when calling RenderApi->postGenerateV1ProjectsProjectIdGeneratePost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **projectId** | **String**|  | 
 **generateRequestBody** | [**GenerateRequestBody**](GenerateRequestBody.md)|  | 
 **xBusinessId** | **String**|  | [optional] 
 **authorization** | **String**|  | [optional] 

### Return type

[**GenerateResponse**](GenerateResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **postRetryFailedOutputsV1JobsJobIdRetryFailedPost**
> RetryFailedResponse postRetryFailedOutputsV1JobsJobIdRetryFailedPost(jobId, xBusinessId, authorization)

P1-21 partial retry: re-queue only failed render outputs, keeping done ones

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getRenderApi();
final String jobId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String xBusinessId = xBusinessId_example; // String | 
final String authorization = authorization_example; // String | 

try {
    final response = api.postRetryFailedOutputsV1JobsJobIdRetryFailedPost(jobId, xBusinessId, authorization);
    print(response);
} on DioException catch (e) {
    print('Exception when calling RenderApi->postRetryFailedOutputsV1JobsJobIdRetryFailedPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **jobId** | **String**|  | 
 **xBusinessId** | **String**|  | [optional] 
 **authorization** | **String**|  | [optional] 

### Return type

[**RetryFailedResponse**](RetryFailedResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

