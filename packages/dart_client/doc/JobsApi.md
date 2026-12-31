# reelvani_api.api.JobsApi

## Load the API package
```dart
import 'package:reelvani_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**getJobEventsV1JobsJobIdEventsGet**](JobsApi.md#getjobeventsv1jobsjobideventsget) | **GET** /v1/jobs/{job_id}/events | Stream job progress via Server-Sent Events (falls back to GET /jobs/{id})
[**getJobV1JobsJobIdGet**](JobsApi.md#getjobv1jobsjobidget) | **GET** /v1/jobs/{job_id} | Poll job progress, stage, and per-output states (SSE fallback)
[**postJobCancelV1JobsJobIdCancelPost**](JobsApi.md#postjobcancelv1jobsjobidcancelpost) | **POST** /v1/jobs/{job_id}/cancel | Request cancellation between stages (keeps completed files)
[**postJobDownloadAllV1JobsJobIdDownloadAllPost**](JobsApi.md#postjobdownloadallv1jobsjobiddownloadallpost) | **POST** /v1/jobs/{job_id}/download-all | Queue a worker-built ZIP containing all completed outputs for a job
[**postJobV1JobsPost**](JobsApi.md#postjobv1jobspost) | **POST** /v1/jobs | Create an idempotent background job (double tap returns existing job)


# **getJobEventsV1JobsJobIdEventsGet**
> JsonObject getJobEventsV1JobsJobIdEventsGet(jobId, xBusinessId, authorization)

Stream job progress via Server-Sent Events (falls back to GET /jobs/{id})

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getJobsApi();
final String jobId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String xBusinessId = xBusinessId_example; // String | 
final String authorization = authorization_example; // String | 

try {
    final response = api.getJobEventsV1JobsJobIdEventsGet(jobId, xBusinessId, authorization);
    print(response);
} on DioException catch (e) {
    print('Exception when calling JobsApi->getJobEventsV1JobsJobIdEventsGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **jobId** | **String**|  | 
 **xBusinessId** | **String**|  | [optional] 
 **authorization** | **String**|  | [optional] 

### Return type

[**JsonObject**](JsonObject.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getJobV1JobsJobIdGet**
> JobResponse getJobV1JobsJobIdGet(jobId, xBusinessId, authorization)

Poll job progress, stage, and per-output states (SSE fallback)

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getJobsApi();
final String jobId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String xBusinessId = xBusinessId_example; // String | 
final String authorization = authorization_example; // String | 

try {
    final response = api.getJobV1JobsJobIdGet(jobId, xBusinessId, authorization);
    print(response);
} on DioException catch (e) {
    print('Exception when calling JobsApi->getJobV1JobsJobIdGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **jobId** | **String**|  | 
 **xBusinessId** | **String**|  | [optional] 
 **authorization** | **String**|  | [optional] 

### Return type

[**JobResponse**](JobResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **postJobCancelV1JobsJobIdCancelPost**
> JobCancelResponse postJobCancelV1JobsJobIdCancelPost(jobId, xBusinessId, authorization)

Request cancellation between stages (keeps completed files)

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getJobsApi();
final String jobId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String xBusinessId = xBusinessId_example; // String | 
final String authorization = authorization_example; // String | 

try {
    final response = api.postJobCancelV1JobsJobIdCancelPost(jobId, xBusinessId, authorization);
    print(response);
} on DioException catch (e) {
    print('Exception when calling JobsApi->postJobCancelV1JobsJobIdCancelPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **jobId** | **String**|  | 
 **xBusinessId** | **String**|  | [optional] 
 **authorization** | **String**|  | [optional] 

### Return type

[**JobCancelResponse**](JobCancelResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **postJobDownloadAllV1JobsJobIdDownloadAllPost**
> DownloadAllResponse postJobDownloadAllV1JobsJobIdDownloadAllPost(jobId, xBusinessId, authorization)

Queue a worker-built ZIP containing all completed outputs for a job

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getJobsApi();
final String jobId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String xBusinessId = xBusinessId_example; // String | 
final String authorization = authorization_example; // String | 

try {
    final response = api.postJobDownloadAllV1JobsJobIdDownloadAllPost(jobId, xBusinessId, authorization);
    print(response);
} on DioException catch (e) {
    print('Exception when calling JobsApi->postJobDownloadAllV1JobsJobIdDownloadAllPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **jobId** | **String**|  | 
 **xBusinessId** | **String**|  | [optional] 
 **authorization** | **String**|  | [optional] 

### Return type

[**DownloadAllResponse**](DownloadAllResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **postJobV1JobsPost**
> JobResponse postJobV1JobsPost(jobCreateBody, xBusinessId, authorization)

Create an idempotent background job (double tap returns existing job)

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getJobsApi();
final JobCreateBody jobCreateBody = ; // JobCreateBody | 
final String xBusinessId = xBusinessId_example; // String | 
final String authorization = authorization_example; // String | 

try {
    final response = api.postJobV1JobsPost(jobCreateBody, xBusinessId, authorization);
    print(response);
} on DioException catch (e) {
    print('Exception when calling JobsApi->postJobV1JobsPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **jobCreateBody** | [**JobCreateBody**](JobCreateBody.md)|  | 
 **xBusinessId** | **String**|  | [optional] 
 **authorization** | **String**|  | [optional] 

### Return type

[**JobResponse**](JobResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

