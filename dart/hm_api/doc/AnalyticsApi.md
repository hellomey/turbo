# hm_api.api.AnalyticsApi

## Load the API package
```dart
import 'package:hm_api/api.dart';
```

All URIs are relative to *https://api.heymey.app*

Method | HTTP request | Description
------------- | ------------- | -------------
[**ingestAnalyticsEvents**](AnalyticsApi.md#ingestanalyticsevents) | **POST** /v1/me/events | First-party product events, up to 50 per batch. Stored only for adults who gave analytics consent; otherwise every event is dropped. Unknown names and personal-data props are dropped.


# **ingestAnalyticsEvents**
> AnalyticsEventsAck ingestAnalyticsEvents(idempotencyKey, analyticsEventsBody)

First-party product events, up to 50 per batch. Stored only for adults who gave analytics consent; otherwise every event is dropped. Unknown names and personal-data props are dropped.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = AnalyticsApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final analyticsEventsBody = AnalyticsEventsBody(); // AnalyticsEventsBody | 

try {
    final result = api_instance.ingestAnalyticsEvents(idempotencyKey, analyticsEventsBody);
    print(result);
} catch (e) {
    print('Exception when calling AnalyticsApi->ingestAnalyticsEvents: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **analyticsEventsBody** | [**AnalyticsEventsBody**](AnalyticsEventsBody.md)|  | [optional] 

### Return type

[**AnalyticsEventsAck**](AnalyticsEventsAck.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

