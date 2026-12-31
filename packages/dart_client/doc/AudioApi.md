# reelvani_api.api.AudioApi

## Load the API package
```dart
import 'package:reelvani_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**getCaptionsSrtV1ProjectsProjectIdCaptionsSrtGet**](AudioApi.md#getcaptionssrtv1projectsprojectidcaptionssrtget) | **GET** /v1/projects/{project_id}/captions.srt | Export timed EDL captions as UTF-8 SubRip (.srt)
[**listMusicTracksV1MusicTracksGet**](AudioApi.md#listmusictracksv1musictracksget) | **GET** /v1/music-tracks | List licensed background music tracks (only verified licence_id rows)
[**postMusicPolicyCheckV1MusicPolicyCheckPost**](AudioApi.md#postmusicpolicycheckv1musicpolicycheckpost) | **POST** /v1/music/policy-check | Policy Shield check warning when uploaded music lacks a licence ID
[**postVoiceoverTtsV1ProjectsProjectIdVoiceoverTtsPost**](AudioApi.md#postvoiceoverttsv1projectsprojectidvoiceoverttspost) | **POST** /v1/projects/{project_id}/voiceover/tts | Generate standard AI narration (explicit opt-in; Zero-AI Face Lock blocks cloning)


# **getCaptionsSrtV1ProjectsProjectIdCaptionsSrtGet**
> getCaptionsSrtV1ProjectsProjectIdCaptionsSrtGet(projectId, xBusinessId, authorization)

Export timed EDL captions as UTF-8 SubRip (.srt)

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getAudioApi();
final String projectId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String xBusinessId = xBusinessId_example; // String | 
final String authorization = authorization_example; // String | 

try {
    api.getCaptionsSrtV1ProjectsProjectIdCaptionsSrtGet(projectId, xBusinessId, authorization);
} on DioException catch (e) {
    print('Exception when calling AudioApi->getCaptionsSrtV1ProjectsProjectIdCaptionsSrtGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **projectId** | **String**|  | 
 **xBusinessId** | **String**|  | [optional] 
 **authorization** | **String**|  | [optional] 

### Return type

void (empty response body)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listMusicTracksV1MusicTracksGet**
> BuiltList<MusicTrackItem> listMusicTracksV1MusicTracksGet()

List licensed background music tracks (only verified licence_id rows)

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getAudioApi();

try {
    final response = api.listMusicTracksV1MusicTracksGet();
    print(response);
} on DioException catch (e) {
    print('Exception when calling AudioApi->listMusicTracksV1MusicTracksGet: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**BuiltList&lt;MusicTrackItem&gt;**](MusicTrackItem.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **postMusicPolicyCheckV1MusicPolicyCheckPost**
> MusicPolicyCheckResponse postMusicPolicyCheckV1MusicPolicyCheckPost(musicPolicyCheckBody)

Policy Shield check warning when uploaded music lacks a licence ID

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getAudioApi();
final MusicPolicyCheckBody musicPolicyCheckBody = ; // MusicPolicyCheckBody | 

try {
    final response = api.postMusicPolicyCheckV1MusicPolicyCheckPost(musicPolicyCheckBody);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AudioApi->postMusicPolicyCheckV1MusicPolicyCheckPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **musicPolicyCheckBody** | [**MusicPolicyCheckBody**](MusicPolicyCheckBody.md)|  | 

### Return type

[**MusicPolicyCheckResponse**](MusicPolicyCheckResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **postVoiceoverTtsV1ProjectsProjectIdVoiceoverTtsPost**
> TtsResponseBody postVoiceoverTtsV1ProjectsProjectIdVoiceoverTtsPost(projectId, ttsRequestBody, xBusinessId, authorization)

Generate standard AI narration (explicit opt-in; Zero-AI Face Lock blocks cloning)

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getAudioApi();
final String projectId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final TtsRequestBody ttsRequestBody = ; // TtsRequestBody | 
final String xBusinessId = xBusinessId_example; // String | 
final String authorization = authorization_example; // String | 

try {
    final response = api.postVoiceoverTtsV1ProjectsProjectIdVoiceoverTtsPost(projectId, ttsRequestBody, xBusinessId, authorization);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AudioApi->postVoiceoverTtsV1ProjectsProjectIdVoiceoverTtsPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **projectId** | **String**|  | 
 **ttsRequestBody** | [**TtsRequestBody**](TtsRequestBody.md)|  | 
 **xBusinessId** | **String**|  | [optional] 
 **authorization** | **String**|  | [optional] 

### Return type

[**TtsResponseBody**](TtsResponseBody.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

