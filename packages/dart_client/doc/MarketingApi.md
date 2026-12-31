# reelvani_api.api.MarketingApi

## Load the API package
```dart
import 'package:reelvani_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**postMarketingEventV1AnalyticsEventPost**](MarketingApi.md#postmarketingeventv1analyticseventpost) | **POST** /v1/analytics/event | Record a cookie-free first-party marketing event (no PII, no IP stored)
[**postWaitlistV1WaitlistPost**](MarketingApi.md#postwaitlistv1waitlistpost) | **POST** /v1/waitlist | Join the public waitlist (phone or email, consent, honeypot, rate limit, dedupe, no OTP)


# **postMarketingEventV1AnalyticsEventPost**
> BuiltMap<String, String?> postMarketingEventV1AnalyticsEventPost(marketingEventBody)

Record a cookie-free first-party marketing event (no PII, no IP stored)

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getMarketingApi();
final MarketingEventBody marketingEventBody = ; // MarketingEventBody | 

try {
    final response = api.postMarketingEventV1AnalyticsEventPost(marketingEventBody);
    print(response);
} on DioException catch (e) {
    print('Exception when calling MarketingApi->postMarketingEventV1AnalyticsEventPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **marketingEventBody** | [**MarketingEventBody**](MarketingEventBody.md)|  | 

### Return type

**BuiltMap&lt;String, String?&gt;**

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **postWaitlistV1WaitlistPost**
> WaitlistJoinResponse postWaitlistV1WaitlistPost(waitlistJoinBody)

Join the public waitlist (phone or email, consent, honeypot, rate limit, dedupe, no OTP)

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getMarketingApi();
final WaitlistJoinBody waitlistJoinBody = ; // WaitlistJoinBody | 

try {
    final response = api.postWaitlistV1WaitlistPost(waitlistJoinBody);
    print(response);
} on DioException catch (e) {
    print('Exception when calling MarketingApi->postWaitlistV1WaitlistPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **waitlistJoinBody** | [**WaitlistJoinBody**](WaitlistJoinBody.md)|  | 

### Return type

[**WaitlistJoinResponse**](WaitlistJoinResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

