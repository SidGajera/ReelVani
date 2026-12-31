# reelvani_api.api.AssetsApi

## Load the API package
```dart
import 'package:reelvani_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**deleteAssetV1AssetsAssetIdDelete**](AssetsApi.md#deleteassetv1assetsassetiddelete) | **DELETE** /v1/assets/{asset_id} | Soft-delete an asset
[**getAssetUrlV1AssetsAssetIdUrlGet**](AssetsApi.md#getasseturlv1assetsassetidurlget) | **GET** /v1/assets/{asset_id}/url | Get signed GET URL (expires in 15 minutes maximum, optional Content-Disposition)
[**getAssetsV1AssetsGet**](AssetsApi.md#getassetsv1assetsget) | **GET** /v1/assets | List active business assets (returns 320 thumbnail variant only, ETag supported)
[**postAssetShareLinkV1AssetsAssetIdShareLinkPost**](AssetsApi.md#postassetsharelinkv1assetsassetidsharelinkpost) | **POST** /v1/assets/{asset_id}/share-link | Create a 7-day signed share link redirecting to a &lt;&#x3D;15-min storage URL
[**postAssetUploadCompleteV1AssetsUploadsAssetIdCompletePost**](AssetsApi.md#postassetuploadcompletev1assetsuploadsassetidcompletepost) | **POST** /v1/assets/uploads/{asset_id}/complete | Complete multipart upload and enqueue worker verification/proxy/variants
[**postAssetUploadV1AssetsUploadsPost**](AssetsApi.md#postassetuploadv1assetsuploadspost) | **POST** /v1/assets/uploads | Create multipart upload and return presigned part URLs


# **deleteAssetV1AssetsAssetIdDelete**
> deleteAssetV1AssetsAssetIdDelete(assetId, xBusinessId, authorization)

Soft-delete an asset

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getAssetsApi();
final String assetId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String xBusinessId = xBusinessId_example; // String | 
final String authorization = authorization_example; // String | 

try {
    api.deleteAssetV1AssetsAssetIdDelete(assetId, xBusinessId, authorization);
} on DioException catch (e) {
    print('Exception when calling AssetsApi->deleteAssetV1AssetsAssetIdDelete: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **assetId** | **String**|  | 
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

# **getAssetUrlV1AssetsAssetIdUrlGet**
> SignedAssetUrlResponse getAssetUrlV1AssetsAssetIdUrlGet(assetId, download, xBusinessId, authorization)

Get signed GET URL (expires in 15 minutes maximum, optional Content-Disposition)

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getAssetsApi();
final String assetId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final bool download = true; // bool | 
final String xBusinessId = xBusinessId_example; // String | 
final String authorization = authorization_example; // String | 

try {
    final response = api.getAssetUrlV1AssetsAssetIdUrlGet(assetId, download, xBusinessId, authorization);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AssetsApi->getAssetUrlV1AssetsAssetIdUrlGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **assetId** | **String**|  | 
 **download** | **bool**|  | [optional] [default to false]
 **xBusinessId** | **String**|  | [optional] 
 **authorization** | **String**|  | [optional] 

### Return type

[**SignedAssetUrlResponse**](SignedAssetUrlResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getAssetsV1AssetsGet**
> AssetListResponse getAssetsV1AssetsGet(kind, limit, xBusinessId, authorization)

List active business assets (returns 320 thumbnail variant only, ETag supported)

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getAssetsApi();
final String kind = kind_example; // String | 
final int limit = 56; // int | 
final String xBusinessId = xBusinessId_example; // String | 
final String authorization = authorization_example; // String | 

try {
    final response = api.getAssetsV1AssetsGet(kind, limit, xBusinessId, authorization);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AssetsApi->getAssetsV1AssetsGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **kind** | **String**|  | [optional] 
 **limit** | **int**|  | [optional] [default to 20]
 **xBusinessId** | **String**|  | [optional] 
 **authorization** | **String**|  | [optional] 

### Return type

[**AssetListResponse**](AssetListResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **postAssetShareLinkV1AssetsAssetIdShareLinkPost**
> ShareLinkResponse postAssetShareLinkV1AssetsAssetIdShareLinkPost(assetId, xBusinessId, authorization)

Create a 7-day signed share link redirecting to a <=15-min storage URL

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getAssetsApi();
final String assetId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String xBusinessId = xBusinessId_example; // String | 
final String authorization = authorization_example; // String | 

try {
    final response = api.postAssetShareLinkV1AssetsAssetIdShareLinkPost(assetId, xBusinessId, authorization);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AssetsApi->postAssetShareLinkV1AssetsAssetIdShareLinkPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **assetId** | **String**|  | 
 **xBusinessId** | **String**|  | [optional] 
 **authorization** | **String**|  | [optional] 

### Return type

[**ShareLinkResponse**](ShareLinkResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **postAssetUploadCompleteV1AssetsUploadsAssetIdCompletePost**
> UploadCompleteResponse postAssetUploadCompleteV1AssetsUploadsAssetIdCompletePost(assetId, uploadCompleteBody, xBusinessId, authorization)

Complete multipart upload and enqueue worker verification/proxy/variants

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getAssetsApi();
final String assetId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final UploadCompleteBody uploadCompleteBody = ; // UploadCompleteBody | 
final String xBusinessId = xBusinessId_example; // String | 
final String authorization = authorization_example; // String | 

try {
    final response = api.postAssetUploadCompleteV1AssetsUploadsAssetIdCompletePost(assetId, uploadCompleteBody, xBusinessId, authorization);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AssetsApi->postAssetUploadCompleteV1AssetsUploadsAssetIdCompletePost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **assetId** | **String**|  | 
 **uploadCompleteBody** | [**UploadCompleteBody**](UploadCompleteBody.md)|  | 
 **xBusinessId** | **String**|  | [optional] 
 **authorization** | **String**|  | [optional] 

### Return type

[**UploadCompleteResponse**](UploadCompleteResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **postAssetUploadV1AssetsUploadsPost**
> UploadCreateResponse postAssetUploadV1AssetsUploadsPost(uploadCreateBody, xBusinessId, authorization)

Create multipart upload and return presigned part URLs

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getAssetsApi();
final UploadCreateBody uploadCreateBody = ; // UploadCreateBody | 
final String xBusinessId = xBusinessId_example; // String | 
final String authorization = authorization_example; // String | 

try {
    final response = api.postAssetUploadV1AssetsUploadsPost(uploadCreateBody, xBusinessId, authorization);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AssetsApi->postAssetUploadV1AssetsUploadsPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **uploadCreateBody** | [**UploadCreateBody**](UploadCreateBody.md)|  | 
 **xBusinessId** | **String**|  | [optional] 
 **authorization** | **String**|  | [optional] 

### Return type

[**UploadCreateResponse**](UploadCreateResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

