# reelvani_api.api.BillingApi

## Load the API package
```dart
import 'package:reelvani_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**getPlansV1PlansGet**](BillingApi.md#getplansv1plansget) | **GET** /v1/plans | List plans (Redis-cached catalog with placeholder prices from env)
[**getUsageV1UsageGet**](BillingApi.md#getusagev1usageget) | **GET** /v1/usage | Return current billing period usage (used, limit, resets_on) for active business
[**postBillingCheckoutV1BillingCheckoutPost**](BillingApi.md#postbillingcheckoutv1billingcheckoutpost) | **POST** /v1/billing/checkout | Create hosted payment order in one short request (no DB tx around provider, no card data)
[**postRazorpayWebhookV1WebhooksRazorpayPost**](BillingApi.md#postrazorpaywebhookv1webhooksrazorpaypost) | **POST** /v1/webhooks/razorpay | Verify Razorpay webhook HMAC signature, deduplicate, and enqueue worker processing


# **getPlansV1PlansGet**
> PlansListResponse getPlansV1PlansGet()

List plans (Redis-cached catalog with placeholder prices from env)

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getBillingApi();

try {
    final response = api.getPlansV1PlansGet();
    print(response);
} on DioException catch (e) {
    print('Exception when calling BillingApi->getPlansV1PlansGet: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**PlansListResponse**](PlansListResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getUsageV1UsageGet**
> UsageResponse getUsageV1UsageGet(xBusinessId, authorization)

Return current billing period usage (used, limit, resets_on) for active business

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getBillingApi();
final String xBusinessId = xBusinessId_example; // String | 
final String authorization = authorization_example; // String | 

try {
    final response = api.getUsageV1UsageGet(xBusinessId, authorization);
    print(response);
} on DioException catch (e) {
    print('Exception when calling BillingApi->getUsageV1UsageGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **xBusinessId** | **String**|  | [optional] 
 **authorization** | **String**|  | [optional] 

### Return type

[**UsageResponse**](UsageResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **postBillingCheckoutV1BillingCheckoutPost**
> CheckoutResponse postBillingCheckoutV1BillingCheckoutPost(checkoutRequestBody, xBusinessId, authorization)

Create hosted payment order in one short request (no DB tx around provider, no card data)

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getBillingApi();
final CheckoutRequestBody checkoutRequestBody = ; // CheckoutRequestBody | 
final String xBusinessId = xBusinessId_example; // String | 
final String authorization = authorization_example; // String | 

try {
    final response = api.postBillingCheckoutV1BillingCheckoutPost(checkoutRequestBody, xBusinessId, authorization);
    print(response);
} on DioException catch (e) {
    print('Exception when calling BillingApi->postBillingCheckoutV1BillingCheckoutPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **checkoutRequestBody** | [**CheckoutRequestBody**](CheckoutRequestBody.md)|  | 
 **xBusinessId** | **String**|  | [optional] 
 **authorization** | **String**|  | [optional] 

### Return type

[**CheckoutResponse**](CheckoutResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **postRazorpayWebhookV1WebhooksRazorpayPost**
> WebhookAckResponse postRazorpayWebhookV1WebhooksRazorpayPost()

Verify Razorpay webhook HMAC signature, deduplicate, and enqueue worker processing

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getBillingApi();

try {
    final response = api.postRazorpayWebhookV1WebhooksRazorpayPost();
    print(response);
} on DioException catch (e) {
    print('Exception when calling BillingApi->postRazorpayWebhookV1WebhooksRazorpayPost: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**WebhookAckResponse**](WebhookAckResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

