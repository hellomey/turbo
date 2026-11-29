# hm_api.api.ContentApi

## Load the API package
```dart
import 'package:hm_api/api.dart';
```

All URIs are relative to *https://api.heymey.app*

Method | HTTP request | Description
------------- | ------------- | -------------
[**getLesson**](ContentApi.md#getlesson) | **GET** /v1/topics/{topicId}/lesson | 
[**lessonForReview**](ContentApi.md#lessonforreview) | **GET** /v1/desk/review/lessons/{lessonId} | One lesson with its source. Role REVIEWER or ADMIN.
[**listContentPacks**](ContentApi.md#listcontentpacks) | **GET** /v1/content/packs | Offline packs for an exam with SHA-256 checksums (§39). Free users: free packs only.
[**questionForReview**](ContentApi.md#questionforreview) | **GET** /v1/desk/review/questions/{questionId} | One question with its marked answer and source. Role REVIEWER or ADMIN.
[**reportQuestion**](ContentApi.md#reportquestion) | **POST** /v1/questions/{questionId}/reports | Report a problem with a question (§19.4 Q34). Goes to the content fix loop.
[**reviewDecide**](ContentApi.md#reviewdecide) | **POST** /v1/desk/review/decisions | Verify (publishes), send back with a note, or reject with a note. Role REVIEWER or ADMIN. Audited.
[**reviewQueue**](ContentApi.md#reviewqueue) | **GET** /v1/desk/review/queue | Questions and lessons waiting for review, oldest first. Role REVIEWER or ADMIN.
[**reviewReports**](ContentApi.md#reviewreports) | **GET** /v1/desk/review/reports | Correction log: aspirants' Report a mistake, newest first. Role REVIEWER or ADMIN.
[**reviewSummary**](ContentApi.md#reviewsummary) | **GET** /v1/desk/review/summary | Review Desk counts. Role REVIEWER or ADMIN.
[**setReportStatus**](ContentApi.md#setreportstatus) | **POST** /v1/desk/review/reports/{reportId}/status | Mark a report triaged, fixed or not a mistake. Role REVIEWER or ADMIN. Audited.


# **getLesson**
> Lesson getLesson(topicId)



### Example
```dart
import 'package:hm_api/api.dart';

final api_instance = ContentApi();
final topicId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.getLesson(topicId);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->getLesson: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **topicId** | **String**|  | 

### Return type

[**Lesson**](Lesson.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **lessonForReview**
> LessonForReview lessonForReview(lessonId)

One lesson with its source. Role REVIEWER or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ContentApi();
final lessonId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.lessonForReview(lessonId);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->lessonForReview: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **lessonId** | **String**|  | 

### Return type

[**LessonForReview**](LessonForReview.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listContentPacks**
> ContentPackList listContentPacks(examCode)

Offline packs for an exam with SHA-256 checksums (§39). Free users: free packs only.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ContentApi();
final examCode = examCode_example; // String | 

try {
    final result = api_instance.listContentPacks(examCode);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->listContentPacks: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **examCode** | **String**|  | 

### Return type

[**ContentPackList**](ContentPackList.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **questionForReview**
> QuestionForReview questionForReview(questionId)

One question with its marked answer and source. Role REVIEWER or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ContentApi();
final questionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.questionForReview(questionId);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->questionForReview: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **questionId** | **String**|  | 

### Return type

[**QuestionForReview**](QuestionForReview.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **reportQuestion**
> QuestionReportAck reportQuestion(questionId, idempotencyKey, questionReportBody)

Report a problem with a question (§19.4 Q34). Goes to the content fix loop.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ContentApi();
final questionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final questionReportBody = QuestionReportBody(); // QuestionReportBody | 

try {
    final result = api_instance.reportQuestion(questionId, idempotencyKey, questionReportBody);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->reportQuestion: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **questionId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **questionReportBody** | [**QuestionReportBody**](QuestionReportBody.md)|  | [optional] 

### Return type

[**QuestionReportAck**](QuestionReportAck.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **reviewDecide**
> ReviewDecisionResult reviewDecide(idempotencyKey, reviewDecisionBody)

Verify (publishes), send back with a note, or reject with a note. Role REVIEWER or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ContentApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final reviewDecisionBody = ReviewDecisionBody(); // ReviewDecisionBody | 

try {
    final result = api_instance.reviewDecide(idempotencyKey, reviewDecisionBody);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->reviewDecide: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **reviewDecisionBody** | [**ReviewDecisionBody**](ReviewDecisionBody.md)|  | [optional] 

### Return type

[**ReviewDecisionResult**](ReviewDecisionResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **reviewQueue**
> ReviewQueuePage reviewQueue(kind, status, q, offset, limit)

Questions and lessons waiting for review, oldest first. Role REVIEWER or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ContentApi();
final kind = ; // ReviewKind | 
final status = status_example; // String | 
final q = q_example; // String | 
final offset = 56; // int | 
final limit = 56; // int | 

try {
    final result = api_instance.reviewQueue(kind, status, q, offset, limit);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->reviewQueue: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **kind** | [**ReviewKind**](.md)|  | [optional] 
 **status** | **String**|  | [optional] 
 **q** | **String**|  | [optional] 
 **offset** | **int**|  | [optional] [default to 0]
 **limit** | **int**|  | [optional] [default to 20]

### Return type

[**ReviewQueuePage**](ReviewQueuePage.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **reviewReports**
> ReviewReportPage reviewReports(status, offset, limit)

Correction log: aspirants' Report a mistake, newest first. Role REVIEWER or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ContentApi();
final status = ; // ReportStatus | 
final offset = 56; // int | 
final limit = 56; // int | 

try {
    final result = api_instance.reviewReports(status, offset, limit);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->reviewReports: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **status** | [**ReportStatus**](.md)|  | [optional] 
 **offset** | **int**|  | [optional] [default to 0]
 **limit** | **int**|  | [optional] [default to 20]

### Return type

[**ReviewReportPage**](ReviewReportPage.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **reviewSummary**
> ReviewSummary reviewSummary()

Review Desk counts. Role REVIEWER or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ContentApi();

try {
    final result = api_instance.reviewSummary();
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->reviewSummary: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**ReviewSummary**](ReviewSummary.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **setReportStatus**
> ReportStatusResult setReportStatus(reportId, idempotencyKey, reportStatusBody)

Mark a report triaged, fixed or not a mistake. Role REVIEWER or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ContentApi();
final reportId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final reportStatusBody = ReportStatusBody(); // ReportStatusBody | 

try {
    final result = api_instance.setReportStatus(reportId, idempotencyKey, reportStatusBody);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->setReportStatus: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **reportId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **reportStatusBody** | [**ReportStatusBody**](ReportStatusBody.md)|  | [optional] 

### Return type

[**ReportStatusResult**](ReportStatusResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

