# reelvani_api.api.ObservabilityApi

## Load the API package
```dart
import 'package:reelvani_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**autoscaleSignalMetricsAutoscaleGet**](ObservabilityApi.md#autoscalesignalmetricsautoscaleget) | **GET** /metrics/autoscale | Queue depth signal for host/systemd worker autoscaling


# **autoscaleSignalMetricsAutoscaleGet**
> BuiltMap<String, JsonObject?> autoscaleSignalMetricsAutoscaleGet()

Queue depth signal for host/systemd worker autoscaling

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getObservabilityApi();

try {
    final response = api.autoscaleSignalMetricsAutoscaleGet();
    print(response);
} on DioException catch (e) {
    print('Exception when calling ObservabilityApi->autoscaleSignalMetricsAutoscaleGet: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**BuiltMap&lt;String, JsonObject?&gt;**](JsonObject.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

