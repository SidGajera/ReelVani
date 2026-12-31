# reelvani_api.api.TicketsApi

## Load the API package
```dart
import 'package:reelvani_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**createTicketV1TicketsPost**](TicketsApi.md#createticketv1ticketspost) | **POST** /v1/tickets | Create Ticket
[**getMyTicketV1TicketsTicketIdGet**](TicketsApi.md#getmyticketv1ticketsticketidget) | **GET** /v1/tickets/{ticket_id} | Get My Ticket
[**listMyTicketsV1TicketsGet**](TicketsApi.md#listmyticketsv1ticketsget) | **GET** /v1/tickets | List My Tickets
[**listTicketSectionsV1TicketsSectionsGet**](TicketsApi.md#listticketsectionsv1ticketssectionsget) | **GET** /v1/tickets/sections | List Ticket Sections
[**rateResolvedTicketV1TicketsTicketIdRatePost**](TicketsApi.md#rateresolvedticketv1ticketsticketidratepost) | **POST** /v1/tickets/{ticket_id}/rate | Rate Resolved Ticket
[**replyToMyTicketV1TicketsTicketIdRepliesPost**](TicketsApi.md#replytomyticketv1ticketsticketidrepliespost) | **POST** /v1/tickets/{ticket_id}/replies | Reply To My Ticket


# **createTicketV1TicketsPost**
> TicketSummaryResponse createTicketV1TicketsPost(ticketCreateBody, authorization)

Create Ticket

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getTicketsApi();
final TicketCreateBody ticketCreateBody = ; // TicketCreateBody | 
final String authorization = authorization_example; // String | 

try {
    final response = api.createTicketV1TicketsPost(ticketCreateBody, authorization);
    print(response);
} on DioException catch (e) {
    print('Exception when calling TicketsApi->createTicketV1TicketsPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **ticketCreateBody** | [**TicketCreateBody**](TicketCreateBody.md)|  | 
 **authorization** | **String**|  | [optional] 

### Return type

[**TicketSummaryResponse**](TicketSummaryResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getMyTicketV1TicketsTicketIdGet**
> TicketDetailResponse getMyTicketV1TicketsTicketIdGet(ticketId, authorization)

Get My Ticket

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getTicketsApi();
final String ticketId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String authorization = authorization_example; // String | 

try {
    final response = api.getMyTicketV1TicketsTicketIdGet(ticketId, authorization);
    print(response);
} on DioException catch (e) {
    print('Exception when calling TicketsApi->getMyTicketV1TicketsTicketIdGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **ticketId** | **String**|  | 
 **authorization** | **String**|  | [optional] 

### Return type

[**TicketDetailResponse**](TicketDetailResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listMyTicketsV1TicketsGet**
> TicketListResponse listMyTicketsV1TicketsGet(limit, authorization)

List My Tickets

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getTicketsApi();
final int limit = 56; // int | 
final String authorization = authorization_example; // String | 

try {
    final response = api.listMyTicketsV1TicketsGet(limit, authorization);
    print(response);
} on DioException catch (e) {
    print('Exception when calling TicketsApi->listMyTicketsV1TicketsGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **limit** | **int**|  | [optional] [default to 20]
 **authorization** | **String**|  | [optional] 

### Return type

[**TicketListResponse**](TicketListResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listTicketSectionsV1TicketsSectionsGet**
> TicketSectionsListResponse listTicketSectionsV1TicketsSectionsGet()

List Ticket Sections

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getTicketsApi();

try {
    final response = api.listTicketSectionsV1TicketsSectionsGet();
    print(response);
} on DioException catch (e) {
    print('Exception when calling TicketsApi->listTicketSectionsV1TicketsSectionsGet: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**TicketSectionsListResponse**](TicketSectionsListResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **rateResolvedTicketV1TicketsTicketIdRatePost**
> TicketSummaryResponse rateResolvedTicketV1TicketsTicketIdRatePost(ticketId, ticketRateBody, authorization)

Rate Resolved Ticket

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getTicketsApi();
final String ticketId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final TicketRateBody ticketRateBody = ; // TicketRateBody | 
final String authorization = authorization_example; // String | 

try {
    final response = api.rateResolvedTicketV1TicketsTicketIdRatePost(ticketId, ticketRateBody, authorization);
    print(response);
} on DioException catch (e) {
    print('Exception when calling TicketsApi->rateResolvedTicketV1TicketsTicketIdRatePost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **ticketId** | **String**|  | 
 **ticketRateBody** | [**TicketRateBody**](TicketRateBody.md)|  | 
 **authorization** | **String**|  | [optional] 

### Return type

[**TicketSummaryResponse**](TicketSummaryResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **replyToMyTicketV1TicketsTicketIdRepliesPost**
> TicketMessagePublic replyToMyTicketV1TicketsTicketIdRepliesPost(ticketId, ticketReplyBody, authorization)

Reply To My Ticket

### Example
```dart
import 'package:reelvani_api/api.dart';

final api = ReelvaniApi().getTicketsApi();
final String ticketId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final TicketReplyBody ticketReplyBody = ; // TicketReplyBody | 
final String authorization = authorization_example; // String | 

try {
    final response = api.replyToMyTicketV1TicketsTicketIdRepliesPost(ticketId, ticketReplyBody, authorization);
    print(response);
} on DioException catch (e) {
    print('Exception when calling TicketsApi->replyToMyTicketV1TicketsTicketIdRepliesPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **ticketId** | **String**|  | 
 **ticketReplyBody** | [**TicketReplyBody**](TicketReplyBody.md)|  | 
 **authorization** | **String**|  | [optional] 

### Return type

[**TicketMessagePublic**](TicketMessagePublic.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

