# hm_api.api.SquadsApi

## Load the API package
```dart
import 'package:hm_api/api.dart';
```

All URIs are relative to *https://api.heymey.app*

Method | HTTP request | Description
------------- | ------------- | -------------
[**createSquad**](SquadsApi.md#createsquad) | **POST** /v1/squads | Start a squad. I become its captain.
[**discoverSquads**](SquadsApi.md#discoversquads) | **GET** /v1/squads/discover | Open squads for me: near me (same district), for my exam, or all.
[**joinSquad**](SquadsApi.md#joinsquad) | **POST** /v1/squads/join | Join an open squad, or any squad with its invite code.
[**leaveSquad**](SquadsApi.md#leavesquad) | **POST** /v1/squads/{squadId}/leave | Leave a squad.
[**markSquadRead**](SquadsApi.md#marksquadread) | **POST** /v1/squads/{squadId}/read | Mark this squad chat read up to now (when the chat is opened).
[**myNudges**](SquadsApi.md#mynudges) | **GET** /v1/me/nudges | Wake-up nudges I have not seen.
[**mySquads**](SquadsApi.md#mysquads) | **GET** /v1/squads/mine | Squads I am in (up to 3), with invite codes.
[**nudgeSquadMate**](SquadsApi.md#nudgesquadmate) | **POST** /v1/squads/{squadId}/nudge | Send a friendly wake-up nudge to a squad mate (once every 6 hours each).
[**postSquadMessage**](SquadsApi.md#postsquadmessage) | **POST** /v1/squads/{squadId}/messages | Send a chat message. No phone numbers, links, emails or handles.
[**rankings**](SquadsApi.md#rankings) | **GET** /v1/rankings | Study hours or Points this week or month, for my exam, district, a squad of mine, or everyone. Opted-in people only.
[**reportSquadMessage**](SquadsApi.md#reportsquadmessage) | **POST** /v1/squads/messages/{messageId}/report | Report a message to the moderators.
[**seenNudges**](SquadsApi.md#seennudges) | **POST** /v1/me/nudges/seen | Mark my nudges as seen.
[**setSquadPrivacy**](SquadsApi.md#setsquadprivacy) | **POST** /v1/squads/{squadId}/privacy | Show or hide when I am studying and my weekly hours in this squad.
[**squadChats**](SquadsApi.md#squadchats) | **GET** /v1/squads/chats | My squad chats: last message and unread count each, newest first. Polled about once a minute.
[**squadDetail**](SquadsApi.md#squaddetail) | **GET** /v1/squads/{squadId} | A squad I am in: members, who is studying now, and weekly hours of members who share them.
[**squadMessages**](SquadsApi.md#squadmessages) | **GET** /v1/squads/{squadId}/messages | Chat messages, newest 50, or those after a time (polling). Moderated messages come back hidden.
[**squadRanking**](SquadsApi.md#squadranking) | **GET** /v1/squads/ranking | This week: squads of my main exam ranked by the study hours members chose to share.


# **createSquad**
> Squad createSquad(idempotencyKey, createSquadBody)

Start a squad. I become its captain.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SquadsApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final createSquadBody = CreateSquadBody(); // CreateSquadBody | 

try {
    final result = api_instance.createSquad(idempotencyKey, createSquadBody);
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->createSquad: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **createSquadBody** | [**CreateSquadBody**](CreateSquadBody.md)|  | [optional] 

### Return type

[**Squad**](Squad.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **discoverSquads**
> SquadList discoverSquads(scope, q)

Open squads for me: near me (same district), for my exam, or all.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SquadsApi();
final scope = scope_example; // String | 
final q = q_example; // String | 

try {
    final result = api_instance.discoverSquads(scope, q);
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->discoverSquads: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **scope** | **String**|  | [optional] [default to 'nearby']
 **q** | **String**|  | [optional] 

### Return type

[**SquadList**](SquadList.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **joinSquad**
> Squad joinSquad(idempotencyKey, joinSquadBody)

Join an open squad, or any squad with its invite code.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SquadsApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final joinSquadBody = JoinSquadBody(); // JoinSquadBody | 

try {
    final result = api_instance.joinSquad(idempotencyKey, joinSquadBody);
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->joinSquad: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **joinSquadBody** | [**JoinSquadBody**](JoinSquadBody.md)|  | [optional] 

### Return type

[**Squad**](Squad.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **leaveSquad**
> Ok leaveSquad(squadId, idempotencyKey)

Leave a squad.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SquadsApi();
final squadId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.leaveSquad(squadId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->leaveSquad: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **squadId** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**Ok**](Ok.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **markSquadRead**
> Ok markSquadRead(squadId, idempotencyKey)

Mark this squad chat read up to now (when the chat is opened).

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SquadsApi();
final squadId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.markSquadRead(squadId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->markSquadRead: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **squadId** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**Ok**](Ok.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **myNudges**
> NudgeList myNudges()

Wake-up nudges I have not seen.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SquadsApi();

try {
    final result = api_instance.myNudges();
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->myNudges: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**NudgeList**](NudgeList.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **mySquads**
> SquadList mySquads()

Squads I am in (up to 3), with invite codes.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SquadsApi();

try {
    final result = api_instance.mySquads();
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->mySquads: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**SquadList**](SquadList.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **nudgeSquadMate**
> Ok nudgeSquadMate(squadId, idempotencyKey, nudgeBody)

Send a friendly wake-up nudge to a squad mate (once every 6 hours each).

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SquadsApi();
final squadId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final nudgeBody = NudgeBody(); // NudgeBody | 

try {
    final result = api_instance.nudgeSquadMate(squadId, idempotencyKey, nudgeBody);
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->nudgeSquadMate: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **squadId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **nudgeBody** | [**NudgeBody**](NudgeBody.md)|  | [optional] 

### Return type

[**Ok**](Ok.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **postSquadMessage**
> ChatMessageView postSquadMessage(squadId, idempotencyKey, postChatBody)

Send a chat message. No phone numbers, links, emails or handles.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SquadsApi();
final squadId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final postChatBody = PostChatBody(); // PostChatBody | 

try {
    final result = api_instance.postSquadMessage(squadId, idempotencyKey, postChatBody);
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->postSquadMessage: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **squadId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **postChatBody** | [**PostChatBody**](PostChatBody.md)|  | [optional] 

### Return type

[**ChatMessageView**](ChatMessageView.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **rankings**
> Rankings rankings(board, period, scope, squadId)

Study hours or Points this week or month, for my exam, district, a squad of mine, or everyone. Opted-in people only.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SquadsApi();
final board = board_example; // String | 
final period = period_example; // String | 
final scope = scope_example; // String | 
final squadId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.rankings(board, period, scope, squadId);
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->rankings: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **board** | **String**|  | [optional] [default to 'hours']
 **period** | **String**|  | [optional] [default to 'week']
 **scope** | **String**|  | [optional] [default to 'exam']
 **squadId** | **String**|  | [optional] 

### Return type

[**Rankings**](Rankings.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **reportSquadMessage**
> Ok reportSquadMessage(messageId, idempotencyKey, reportChatBody)

Report a message to the moderators.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SquadsApi();
final messageId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final reportChatBody = ReportChatBody(); // ReportChatBody | 

try {
    final result = api_instance.reportSquadMessage(messageId, idempotencyKey, reportChatBody);
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->reportSquadMessage: $e\n');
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

# **seenNudges**
> Ok seenNudges(idempotencyKey)

Mark my nudges as seen.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SquadsApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.seenNudges(idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->seenNudges: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 

### Return type

[**Ok**](Ok.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **setSquadPrivacy**
> Ok setSquadPrivacy(squadId, idempotencyKey, showStudyingBody)

Show or hide when I am studying and my weekly hours in this squad.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SquadsApi();
final squadId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final showStudyingBody = ShowStudyingBody(); // ShowStudyingBody | 

try {
    final result = api_instance.setSquadPrivacy(squadId, idempotencyKey, showStudyingBody);
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->setSquadPrivacy: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **squadId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **showStudyingBody** | [**ShowStudyingBody**](ShowStudyingBody.md)|  | [optional] 

### Return type

[**Ok**](Ok.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **squadChats**
> ChatInbox squadChats()

My squad chats: last message and unread count each, newest first. Polled about once a minute.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SquadsApi();

try {
    final result = api_instance.squadChats();
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->squadChats: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**ChatInbox**](ChatInbox.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **squadDetail**
> SquadDetail squadDetail(squadId)

A squad I am in: members, who is studying now, and weekly hours of members who share them.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SquadsApi();
final squadId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.squadDetail(squadId);
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->squadDetail: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **squadId** | **String**|  | 

### Return type

[**SquadDetail**](SquadDetail.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **squadMessages**
> ChatPage squadMessages(squadId, after, before)

Chat messages, newest 50, or those after a time (polling). Moderated messages come back hidden.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SquadsApi();
final squadId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final after = 2013-10-20T19:20:30+01:00; // DateTime | 
final before = 2013-10-20T19:20:30+01:00; // DateTime | 

try {
    final result = api_instance.squadMessages(squadId, after, before);
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->squadMessages: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **squadId** | **String**|  | 
 **after** | **DateTime**|  | [optional] 
 **before** | **DateTime**|  | [optional] 

### Return type

[**ChatPage**](ChatPage.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **squadRanking**
> SquadRanking squadRanking()

This week: squads of my main exam ranked by the study hours members chose to share.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SquadsApi();

try {
    final result = api_instance.squadRanking();
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->squadRanking: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**SquadRanking**](SquadRanking.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

