# reelvani_api.api.EditorApi

## Load the API package
```dart
import 'package:reelvani_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**getEdlV1ProjectsProjectIdEdlGet**](EditorApi.md#getedlv1projectsprojectidedlget) | **GET** /v1/projects/{project_id}/edl | Get project EDL JSON
[**getProjectsV1ProjectsGet**](EditorApi.md#getprojectsv1projectsget) | **GET** /v1/projects | List recent projects for the active business (Your Studio P1-23, ETag supported)
[**getSuggestionsV1ProjectsProjectIdSuggestionsGet**](EditorApi.md#getsuggestionsv1projectsprojectidsuggestionsget) | **GET** /v1/projects/{project_id}/suggestions | Get analysis suggestions and P1-16 hook check result
[**postAnalyzeV1ProjectsProjectIdAnalyzePost**](EditorApi.md#postanalyzev1projectsprojectidanalyzepost) | **POST** /v1/projects/{project_id}/analyze | Queue Whisper transcription + dead-air/jump-cut/punch-in/hook analysis
[**postApplySuggestionV1ProjectsProjectIdSuggestionsSuggestionIdApplyPost**](EditorApi.md#postapplysuggestionv1projectsprojectidsuggestionssuggestionidapplypost) | **POST** /v1/projects/{project_id}/suggestions/{suggestion_id}/apply | Apply an approved suggestion onto the EDL without touching source media
[**postCreateProjectV1ProjectsPost**](EditorApi.md#postcreateprojectv1projectspost) | **POST** /v1/projects | Create a draft video project with optional initial EDL JSON
[**postInstructionPreviewV1ProjectsProjectIdInstructionsPreviewPost**](EditorApi.md#postinstructionpreviewv1projectsprojectidinstructionspreviewpost) | **POST** /v1/projects/{project_id}/instructions/preview | Convert typed edit instruction to a previewable suggestion (approve before apply)
[**putEdlV1ProjectsProjectIdEdlPut**](EditorApi.md#putedlv1projectsprojectidedlput) | **PUT** /v1/projects/{project_id}/edl | Save non-destructive EDL JSON with optimistic locking (edl_version)


# **getEdlV1ProjectsProjectIdEdlGet**
> EdlStateResponse getEdlV1ProjectsProjectIdEdlGet(projectId, xBusinessId, authorization)

Get project EDL JSON

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getEditorApi();
final String projectId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String xBusinessId = xBusinessId_example; // String | 
final String authorization = authorization_example; // String | 

try {
    final response = api.getEdlV1ProjectsProjectIdEdlGet(projectId, xBusinessId, authorization);
    print(response);
} on DioException catch (e) {
    print('Exception when calling EditorApi->getEdlV1ProjectsProjectIdEdlGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **projectId** | **String**|  | 
 **xBusinessId** | **String**|  | [optional] 
 **authorization** | **String**|  | [optional] 

### Return type

[**EdlStateResponse**](EdlStateResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getProjectsV1ProjectsGet**
> ProjectListResponse getProjectsV1ProjectsGet(limit, xBusinessId, authorization)

List recent projects for the active business (Your Studio P1-23, ETag supported)

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getEditorApi();
final int limit = 56; // int | 
final String xBusinessId = xBusinessId_example; // String | 
final String authorization = authorization_example; // String | 

try {
    final response = api.getProjectsV1ProjectsGet(limit, xBusinessId, authorization);
    print(response);
} on DioException catch (e) {
    print('Exception when calling EditorApi->getProjectsV1ProjectsGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **limit** | **int**|  | [optional] [default to 20]
 **xBusinessId** | **String**|  | [optional] 
 **authorization** | **String**|  | [optional] 

### Return type

[**ProjectListResponse**](ProjectListResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getSuggestionsV1ProjectsProjectIdSuggestionsGet**
> SuggestionsResponse getSuggestionsV1ProjectsProjectIdSuggestionsGet(projectId, xBusinessId, authorization)

Get analysis suggestions and P1-16 hook check result

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getEditorApi();
final String projectId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String xBusinessId = xBusinessId_example; // String | 
final String authorization = authorization_example; // String | 

try {
    final response = api.getSuggestionsV1ProjectsProjectIdSuggestionsGet(projectId, xBusinessId, authorization);
    print(response);
} on DioException catch (e) {
    print('Exception when calling EditorApi->getSuggestionsV1ProjectsProjectIdSuggestionsGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **projectId** | **String**|  | 
 **xBusinessId** | **String**|  | [optional] 
 **authorization** | **String**|  | [optional] 

### Return type

[**SuggestionsResponse**](SuggestionsResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **postAnalyzeV1ProjectsProjectIdAnalyzePost**
> AnalyzeResponse postAnalyzeV1ProjectsProjectIdAnalyzePost(projectId, analyzeRequestBody, xBusinessId, authorization)

Queue Whisper transcription + dead-air/jump-cut/punch-in/hook analysis

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getEditorApi();
final String projectId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final AnalyzeRequestBody analyzeRequestBody = ; // AnalyzeRequestBody | 
final String xBusinessId = xBusinessId_example; // String | 
final String authorization = authorization_example; // String | 

try {
    final response = api.postAnalyzeV1ProjectsProjectIdAnalyzePost(projectId, analyzeRequestBody, xBusinessId, authorization);
    print(response);
} on DioException catch (e) {
    print('Exception when calling EditorApi->postAnalyzeV1ProjectsProjectIdAnalyzePost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **projectId** | **String**|  | 
 **analyzeRequestBody** | [**AnalyzeRequestBody**](AnalyzeRequestBody.md)|  | 
 **xBusinessId** | **String**|  | [optional] 
 **authorization** | **String**|  | [optional] 

### Return type

[**AnalyzeResponse**](AnalyzeResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **postApplySuggestionV1ProjectsProjectIdSuggestionsSuggestionIdApplyPost**
> EdlStateResponse postApplySuggestionV1ProjectsProjectIdSuggestionsSuggestionIdApplyPost(projectId, suggestionId, xBusinessId, authorization)

Apply an approved suggestion onto the EDL without touching source media

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getEditorApi();
final String projectId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String suggestionId = suggestionId_example; // String | 
final String xBusinessId = xBusinessId_example; // String | 
final String authorization = authorization_example; // String | 

try {
    final response = api.postApplySuggestionV1ProjectsProjectIdSuggestionsSuggestionIdApplyPost(projectId, suggestionId, xBusinessId, authorization);
    print(response);
} on DioException catch (e) {
    print('Exception when calling EditorApi->postApplySuggestionV1ProjectsProjectIdSuggestionsSuggestionIdApplyPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **projectId** | **String**|  | 
 **suggestionId** | **String**|  | 
 **xBusinessId** | **String**|  | [optional] 
 **authorization** | **String**|  | [optional] 

### Return type

[**EdlStateResponse**](EdlStateResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **postCreateProjectV1ProjectsPost**
> ProjectResponse postCreateProjectV1ProjectsPost(projectCreateBody, xBusinessId, authorization)

Create a draft video project with optional initial EDL JSON

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getEditorApi();
final ProjectCreateBody projectCreateBody = ; // ProjectCreateBody | 
final String xBusinessId = xBusinessId_example; // String | 
final String authorization = authorization_example; // String | 

try {
    final response = api.postCreateProjectV1ProjectsPost(projectCreateBody, xBusinessId, authorization);
    print(response);
} on DioException catch (e) {
    print('Exception when calling EditorApi->postCreateProjectV1ProjectsPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **projectCreateBody** | [**ProjectCreateBody**](ProjectCreateBody.md)|  | 
 **xBusinessId** | **String**|  | [optional] 
 **authorization** | **String**|  | [optional] 

### Return type

[**ProjectResponse**](ProjectResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **postInstructionPreviewV1ProjectsProjectIdInstructionsPreviewPost**
> InstructionPreviewResponse postInstructionPreviewV1ProjectsProjectIdInstructionsPreviewPost(projectId, typedInstructionBody, xBusinessId, authorization)

Convert typed edit instruction to a previewable suggestion (approve before apply)

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getEditorApi();
final String projectId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final TypedInstructionBody typedInstructionBody = ; // TypedInstructionBody | 
final String xBusinessId = xBusinessId_example; // String | 
final String authorization = authorization_example; // String | 

try {
    final response = api.postInstructionPreviewV1ProjectsProjectIdInstructionsPreviewPost(projectId, typedInstructionBody, xBusinessId, authorization);
    print(response);
} on DioException catch (e) {
    print('Exception when calling EditorApi->postInstructionPreviewV1ProjectsProjectIdInstructionsPreviewPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **projectId** | **String**|  | 
 **typedInstructionBody** | [**TypedInstructionBody**](TypedInstructionBody.md)|  | 
 **xBusinessId** | **String**|  | [optional] 
 **authorization** | **String**|  | [optional] 

### Return type

[**InstructionPreviewResponse**](InstructionPreviewResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **putEdlV1ProjectsProjectIdEdlPut**
> EdlStateResponse putEdlV1ProjectsProjectIdEdlPut(projectId, edlUpdateBody, xBusinessId, authorization)

Save non-destructive EDL JSON with optimistic locking (edl_version)

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getEditorApi();
final String projectId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final EdlUpdateBody edlUpdateBody = ; // EdlUpdateBody | 
final String xBusinessId = xBusinessId_example; // String | 
final String authorization = authorization_example; // String | 

try {
    final response = api.putEdlV1ProjectsProjectIdEdlPut(projectId, edlUpdateBody, xBusinessId, authorization);
    print(response);
} on DioException catch (e) {
    print('Exception when calling EditorApi->putEdlV1ProjectsProjectIdEdlPut: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **projectId** | **String**|  | 
 **edlUpdateBody** | [**EdlUpdateBody**](EdlUpdateBody.md)|  | 
 **xBusinessId** | **String**|  | [optional] 
 **authorization** | **String**|  | [optional] 

### Return type

[**EdlStateResponse**](EdlStateResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

