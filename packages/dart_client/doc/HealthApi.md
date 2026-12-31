# reelvani_api.api.HealthApi

## Load the API package
```dart
import 'package:reelvani_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**healthApiV1HealthGet**](HealthApi.md#healthapiv1healthget) | **GET** /api/v1/health | Health
[**healthDeepApiV1HealthDeepGet**](HealthApi.md#healthdeepapiv1healthdeepget) | **GET** /api/v1/health/deep | Health Deep
[**healthHealthGet**](HealthApi.md#healthhealthget) | **GET** /health | Liveness check
[**readyReadyGet**](HealthApi.md#readyreadyget) | **GET** /ready | Readiness check (PostgreSQL, Redis, storage)


# **healthApiV1HealthGet**
> HealthResponse healthApiV1HealthGet()

Health

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getHealthApi();

try {
    final response = api.healthApiV1HealthGet();
    print(response);
} on DioException catch (e) {
    print('Exception when calling HealthApi->healthApiV1HealthGet: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**HealthResponse**](HealthResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **healthDeepApiV1HealthDeepGet**
> ReadinessResponse healthDeepApiV1HealthDeepGet()

Health Deep

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getHealthApi();

try {
    final response = api.healthDeepApiV1HealthDeepGet();
    print(response);
} on DioException catch (e) {
    print('Exception when calling HealthApi->healthDeepApiV1HealthDeepGet: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**ReadinessResponse**](ReadinessResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **healthHealthGet**
> HealthResponse healthHealthGet()

Liveness check

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getHealthApi();

try {
    final response = api.healthHealthGet();
    print(response);
} on DioException catch (e) {
    print('Exception when calling HealthApi->healthHealthGet: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**HealthResponse**](HealthResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **readyReadyGet**
> ReadinessResponse readyReadyGet()

Readiness check (PostgreSQL, Redis, storage)

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getHealthApi();

try {
    final response = api.readyReadyGet();
    print(response);
} on DioException catch (e) {
    print('Exception when calling HealthApi->readyReadyGet: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**ReadinessResponse**](ReadinessResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

