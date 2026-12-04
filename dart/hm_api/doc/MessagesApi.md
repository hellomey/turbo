# hm_api.api.MessagesApi

## Load the API package
```dart
import 'package:hm_api/api.dart';
```

All URIs are relative to *https://api.heymey.app*

Method | HTTP request | Description
------------- | ------------- | -------------
[**deleteDirectChat**](MessagesApi.md#deletedirectchat) | **DELETE** /v1/chats/direct/{chatId} | Delete the chat for me. The other person keeps their copy; a new message from them brings the chat back.
[**listDirectChats**](MessagesApi.md#listdirectchats) | **GET** /v1/chats/direct | My one-to-one chats with something to show: last message and unread count each, newest first. Polled about once a minute.
[**listDirectMessages**](MessagesApi.md#listdirectmessages) | **GET** /v1/chats/direct/{chatId}/messages | The newest 50 messages that have not disappeared, oldest first; `after` returns only newer ones.
[**markDirectChatRead**](MessagesApi.md#markdirectchatread) | **POST** /v1/chats/direct/{chatId}/read | Mark this chat read up to now (when it is opened).
[**openDirectChat**](MessagesApi.md#opendirectchat) | **POST** /v1/chats/direct | Open (or start) my chat with one person. Allowed between people who follow each other, or when they allow messages from anyone (DM_NOT_ALLOWED otherwise).
[**reportDirectMessage**](MessagesApi.md#reportdirectmessage) | **POST** /v1/chats/direct/messages/{messageId}/report | Report a message to the moderators. They receive the stored text and a few messages around it.
[**sendDirectMessage**](MessagesApi.md#senddirectmessage) | **POST** /v1/chats/direct/{chatId}/messages | Send a message. Same text rules as squad chat (no phone numbers, links, emails or handles). Stored encrypted; it disappears after the chat timer.
[**updateDirectChat**](MessagesApi.md#updatedirectchat) | **POST** /v1/chats/direct/{chatId}/settings | Mute the chat, or set when new messages disappear: off, 24 hours or 7 days. The timer applies to messages sent from now on.


# **deleteDirectChat**
> Deleted deleteDirectChat(chatId, idempotencyKey)

Delete the chat for me. The other person keeps their copy; a new message from them brings the chat back.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = MessagesApi();
final chatId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.deleteDirectChat(chatId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling MessagesApi->deleteDirectChat: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **chatId** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**Deleted**](Deleted.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listDirectChats**
> DirectChatInbox listDirectChats()

My one-to-one chats with something to show: last message and unread count each, newest first. Polled about once a minute.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = MessagesApi();

try {
    final result = api_instance.listDirectChats();
    print(result);
} catch (e) {
    print('Exception when calling MessagesApi->listDirectChats: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**DirectChatInbox**](DirectChatInbox.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listDirectMessages**
> DirectMessages listDirectMessages(chatId, after)

The newest 50 messages that have not disappeared, oldest first; `after` returns only newer ones.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = MessagesApi();
final chatId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final after = 2013-10-20T19:20:30+01:00; // DateTime | 

try {
    final result = api_instance.listDirectMessages(chatId, after);
    print(result);
} catch (e) {
    print('Exception when calling MessagesApi->listDirectMessages: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **chatId** | **String**|  | 
 **after** | **DateTime**|  | [optional] 

### Return type

[**DirectMessages**](DirectMessages.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **markDirectChatRead**
> Ok markDirectChatRead(chatId, idempotencyKey)

Mark this chat read up to now (when it is opened).

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = MessagesApi();
final chatId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.markDirectChatRead(chatId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling MessagesApi->markDirectChatRead: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **chatId** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**Ok**](Ok.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **openDirectChat**
> DirectChatSummary openDirectChat(idempotencyKey, openDirectChatBody)

Open (or start) my chat with one person. Allowed between people who follow each other, or when they allow messages from anyone (DM_NOT_ALLOWED otherwise).

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = MessagesApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final openDirectChatBody = OpenDirectChatBody(); // OpenDirectChatBody | 

try {
    final result = api_instance.openDirectChat(idempotencyKey, openDirectChatBody);
    print(result);
} catch (e) {
    print('Exception when calling MessagesApi->openDirectChat: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **openDirectChatBody** | [**OpenDirectChatBody**](OpenDirectChatBody.md)|  | [optional] 

### Return type

[**DirectChatSummary**](DirectChatSummary.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **reportDirectMessage**
> Ok reportDirectMessage(messageId, idempotencyKey, reportChatBody)

Report a message to the moderators. They receive the stored text and a few messages around it.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = MessagesApi();
final messageId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final reportChatBody = ReportChatBody(); // ReportChatBody | 

try {
    final result = api_instance.reportDirectMessage(messageId, idempotencyKey, reportChatBody);
    print(result);
} catch (e) {
    print('Exception when calling MessagesApi->reportDirectMessage: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **messageId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **reportChatBody** | [**ReportChatBody**](ReportChatBody.md)|  | [optional] 

### Return type

[**Ok**](Ok.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **sendDirectMessage**
> DirectMessageView sendDirectMessage(chatId, idempotencyKey, sendDirectMessageBody)

Send a message. Same text rules as squad chat (no phone numbers, links, emails or handles). Stored encrypted; it disappears after the chat timer.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = MessagesApi();
final chatId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final sendDirectMessageBody = SendDirectMessageBody(); // SendDirectMessageBody | 

try {
    final result = api_instance.sendDirectMessage(chatId, idempotencyKey, sendDirectMessageBody);
    print(result);
} catch (e) {
    print('Exception when calling MessagesApi->sendDirectMessage: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **chatId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **sendDirectMessageBody** | [**SendDirectMessageBody**](SendDirectMessageBody.md)|  | [optional] 

### Return type

[**DirectMessageView**](DirectMessageView.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateDirectChat**
> DirectChatSettings updateDirectChat(chatId, idempotencyKey, directChatSettingsBody)

Mute the chat, or set when new messages disappear: off, 24 hours or 7 days. The timer applies to messages sent from now on.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = MessagesApi();
final chatId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final directChatSettingsBody = DirectChatSettingsBody(); // DirectChatSettingsBody | 

try {
    final result = api_instance.updateDirectChat(chatId, idempotencyKey, directChatSettingsBody);
    print(result);
} catch (e) {
    print('Exception when calling MessagesApi->updateDirectChat: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **chatId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **directChatSettingsBody** | [**DirectChatSettingsBody**](DirectChatSettingsBody.md)|  | [optional] 

### Return type

[**DirectChatSettings**](DirectChatSettings.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

