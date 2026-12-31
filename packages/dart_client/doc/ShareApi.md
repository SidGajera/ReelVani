# reelvani_api.api.ShareApi

## Load the API package
```dart
import 'package:reelvani_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**getShareRedirectShareTokenGet**](ShareApi.md#getshareredirectsharetokenget) | **GET** /share/{token} | Resolve a 7-day share link into a fresh &lt;&#x3D;15-min signed storage URL


# **getShareRedirectShareTokenGet**
> JsonObject getShareRedirectShareTokenGet(token)

Resolve a 7-day share link into a fresh <=15-min signed storage URL

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getShareApi();
final String token = token_example; // String | 

try {
    final response = api.getShareRedirectShareTokenGet(token);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ShareApi->getShareRedirectShareTokenGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **token** | **String**|  | 

### Return type

[**JsonObject**](JsonObject.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

