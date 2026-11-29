# hm_api.api.DeskApi

## Load the API package
```dart
import 'package:hm_api/api.dart';
```

All URIs are relative to *https://api.heymey.app*

Method | HTTP request | Description
------------- | ------------- | -------------
[**approveExamChange**](DeskApi.md#approveexamchange) | **POST** /v1/desk/exam-changes/{changeId}/approve | Human-approved: publishes an Exam Alert (exams.notification_published) to followers. Audited.
[**enrollDeskTotp**](DeskApi.md#enrolldesktotp) | **POST** /v1/auth/desk/totp/enroll | First Desk sign-in: create the authenticator secret for this staff/partner account.
[**getStallStats**](DeskApi.md#getstallstats) | **GET** /v1/desk/stall | Stall dashboard: challenges started, submitted and passed, sticker codes issued and redeemed. Role OPS, ADMIN or SUPPORT_AGENT.
[**grantStaffRole**](DeskApi.md#grantstaffrole) | **POST** /v1/desk/admin/staff/grant | Admin Desk: give a Desk role by email. Creates the account if it has never signed in. Role ADMIN. Audited.
[**lessonForReview**](DeskApi.md#lessonforreview) | **GET** /v1/desk/review/lessons/{lessonId} | One lesson with its source. Role REVIEWER or ADMIN.
[**listExamChanges**](DeskApi.md#listexamchanges) | **GET** /v1/desk/exam-changes | Ops queue of official-site changes waiting for a human check. Role OPS or ADMIN (checked in the handler).
[**listStaff**](DeskApi.md#liststaff) | **GET** /v1/desk/admin/staff | Admin Desk: everyone with a Desk role and when each role was given. Role ADMIN.
[**questionForReview**](DeskApi.md#questionforreview) | **GET** /v1/desk/review/questions/{questionId} | One question with its marked answer and source. Role REVIEWER or ADMIN.
[**redeemStickerCode**](DeskApi.md#redeemstickercode) | **POST** /v1/desk/sticker-codes/redeem | Staff check a visitor's code and mark it used (one sticker per code). Role OPS, ADMIN or SUPPORT_AGENT. Audited.
[**rejectExamChange**](DeskApi.md#rejectexamchange) | **POST** /v1/desk/exam-changes/{changeId}/reject | 
[**resetStaffAuthenticator**](DeskApi.md#resetstaffauthenticator) | **POST** /v1/desk/admin/staff/reset-authenticator | Admin Desk: a staff member lost their phone. Removes their authenticator and signs them out; they set up a new one at next sign-in. Role ADMIN. Audited.
[**reviewDecide**](DeskApi.md#reviewdecide) | **POST** /v1/desk/review/decisions | Verify (publishes), send back with a note, or reject with a note. Role REVIEWER or ADMIN. Audited.
[**reviewQueue**](DeskApi.md#reviewqueue) | **GET** /v1/desk/review/queue | Questions and lessons waiting for review, oldest first. Role REVIEWER or ADMIN.
[**reviewReports**](DeskApi.md#reviewreports) | **GET** /v1/desk/review/reports | Correction log: aspirants' Report a mistake, newest first. Role REVIEWER or ADMIN.
[**reviewSummary**](DeskApi.md#reviewsummary) | **GET** /v1/desk/review/summary | Review Desk counts. Role REVIEWER or ADMIN.
[**revokeStaffRole**](DeskApi.md#revokestaffrole) | **POST** /v1/desk/admin/staff/revoke | Admin Desk: take a Desk role away. The last Admin cannot be removed. Role ADMIN. Audited.
[**setReportStatus**](DeskApi.md#setreportstatus) | **POST** /v1/desk/review/reports/{reportId}/status | Mark a report triaged, fixed or not a mistake. Role REVIEWER or ADMIN. Audited.
[**verifyDeskTotp**](DeskApi.md#verifydesktotp) | **POST** /v1/auth/desk/totp/verify | Complete Desk sign-in with the authenticator code.


# **approveExamChange**
> ExamChange approveExamChange(changeId, idempotencyKey, approveExamChangeBody)

Human-approved: publishes an Exam Alert (exams.notification_published) to followers. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final changeId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final approveExamChangeBody = ApproveExamChangeBody(); // ApproveExamChangeBody | 

try {
    final result = api_instance.approveExamChange(changeId, idempotencyKey, approveExamChangeBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->approveExamChange: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **changeId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **approveExamChangeBody** | [**ApproveExamChangeBody**](ApproveExamChangeBody.md)|  | [optional] 

### Return type

[**ExamChange**](ExamChange.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **enrollDeskTotp**
> DeskTotpEnrollResponse enrollDeskTotp(idempotencyKey, deskTotpEnrollBody)

First Desk sign-in: create the authenticator secret for this staff/partner account.

### Example
```dart
import 'package:hm_api/api.dart';

final api_instance = DeskApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deskTotpEnrollBody = DeskTotpEnrollBody(); // DeskTotpEnrollBody | 

try {
    final result = api_instance.enrollDeskTotp(idempotencyKey, deskTotpEnrollBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->enrollDeskTotp: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **deskTotpEnrollBody** | [**DeskTotpEnrollBody**](DeskTotpEnrollBody.md)|  | [optional] 

### Return type

[**DeskTotpEnrollResponse**](DeskTotpEnrollResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getStallStats**
> StallStats getStallStats()

Stall dashboard: challenges started, submitted and passed, sticker codes issued and redeemed. Role OPS, ADMIN or SUPPORT_AGENT.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();

try {
    final result = api_instance.getStallStats();
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->getStallStats: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**StallStats**](StallStats.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **grantStaffRole**
> StaffRoleChanged grantStaffRole(idempotencyKey, grantStaffRoleBody)

Admin Desk: give a Desk role by email. Creates the account if it has never signed in. Role ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final grantStaffRoleBody = GrantStaffRoleBody(); // GrantStaffRoleBody | 

try {
    final result = api_instance.grantStaffRole(idempotencyKey, grantStaffRoleBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->grantStaffRole: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **grantStaffRoleBody** | [**GrantStaffRoleBody**](GrantStaffRoleBody.md)|  | [optional] 

### Return type

[**StaffRoleChanged**](StaffRoleChanged.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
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

final api_instance = DeskApi();
final lessonId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.lessonForReview(lessonId);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->lessonForReview: $e\n');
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

# **listExamChanges**
> ExamChangePage listExamChanges(status, cursor, limit)

Ops queue of official-site changes waiting for a human check. Role OPS or ADMIN (checked in the handler).

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final status = ; // ExamChangeStatus | 
final cursor = cursor_example; // String | 
final limit = 56; // int | 

try {
    final result = api_instance.listExamChanges(status, cursor, limit);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->listExamChanges: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **status** | [**ExamChangeStatus**](.md)|  | [optional] 
 **cursor** | **String**|  | [optional] 
 **limit** | **int**|  | [optional] [default to 20]

### Return type

[**ExamChangePage**](ExamChangePage.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listStaff**
> StaffList listStaff()

Admin Desk: everyone with a Desk role and when each role was given. Role ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();

try {
    final result = api_instance.listStaff();
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->listStaff: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**StaffList**](StaffList.md)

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

final api_instance = DeskApi();
final questionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.questionForReview(questionId);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->questionForReview: $e\n');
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

# **redeemStickerCode**
> StickerCodeRedeemed redeemStickerCode(idempotencyKey, redeemStickerCodeBody)

Staff check a visitor's code and mark it used (one sticker per code). Role OPS, ADMIN or SUPPORT_AGENT. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final redeemStickerCodeBody = RedeemStickerCodeBody(); // RedeemStickerCodeBody | 

try {
    final result = api_instance.redeemStickerCode(idempotencyKey, redeemStickerCodeBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->redeemStickerCode: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **redeemStickerCodeBody** | [**RedeemStickerCodeBody**](RedeemStickerCodeBody.md)|  | [optional] 

### Return type

[**StickerCodeRedeemed**](StickerCodeRedeemed.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **rejectExamChange**
> ExamChange rejectExamChange(changeId, idempotencyKey, rejectExamChangeBody)



### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final changeId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final rejectExamChangeBody = RejectExamChangeBody(); // RejectExamChangeBody | 

try {
    final result = api_instance.rejectExamChange(changeId, idempotencyKey, rejectExamChangeBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->rejectExamChange: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **changeId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **rejectExamChangeBody** | [**RejectExamChangeBody**](RejectExamChangeBody.md)|  | [optional] 

### Return type

[**ExamChange**](ExamChange.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **resetStaffAuthenticator**
> StaffTotpReset resetStaffAuthenticator(idempotencyKey, resetStaffTotpBody)

Admin Desk: a staff member lost their phone. Removes their authenticator and signs them out; they set up a new one at next sign-in. Role ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final resetStaffTotpBody = ResetStaffTotpBody(); // ResetStaffTotpBody | 

try {
    final result = api_instance.resetStaffAuthenticator(idempotencyKey, resetStaffTotpBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->resetStaffAuthenticator: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **resetStaffTotpBody** | [**ResetStaffTotpBody**](ResetStaffTotpBody.md)|  | [optional] 

### Return type

[**StaffTotpReset**](StaffTotpReset.md)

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

final api_instance = DeskApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final reviewDecisionBody = ReviewDecisionBody(); // ReviewDecisionBody | 

try {
    final result = api_instance.reviewDecide(idempotencyKey, reviewDecisionBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->reviewDecide: $e\n');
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

final api_instance = DeskApi();
final kind = ; // ReviewKind | 
final status = status_example; // String | 
final q = q_example; // String | 
final offset = 56; // int | 
final limit = 56; // int | 

try {
    final result = api_instance.reviewQueue(kind, status, q, offset, limit);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->reviewQueue: $e\n');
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

final api_instance = DeskApi();
final status = ; // ReportStatus | 
final offset = 56; // int | 
final limit = 56; // int | 

try {
    final result = api_instance.reviewReports(status, offset, limit);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->reviewReports: $e\n');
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

final api_instance = DeskApi();

try {
    final result = api_instance.reviewSummary();
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->reviewSummary: $e\n');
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

# **revokeStaffRole**
> StaffRoleChanged revokeStaffRole(idempotencyKey, revokeStaffRoleBody)

Admin Desk: take a Desk role away. The last Admin cannot be removed. Role ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final revokeStaffRoleBody = RevokeStaffRoleBody(); // RevokeStaffRoleBody | 

try {
    final result = api_instance.revokeStaffRole(idempotencyKey, revokeStaffRoleBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->revokeStaffRole: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **revokeStaffRoleBody** | [**RevokeStaffRoleBody**](RevokeStaffRoleBody.md)|  | [optional] 

### Return type

[**StaffRoleChanged**](StaffRoleChanged.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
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

final api_instance = DeskApi();
final reportId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final reportStatusBody = ReportStatusBody(); // ReportStatusBody | 

try {
    final result = api_instance.setReportStatus(reportId, idempotencyKey, reportStatusBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->setReportStatus: $e\n');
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

# **verifyDeskTotp**
> SessionGranted verifyDeskTotp(idempotencyKey, deskTotpVerifyBody)

Complete Desk sign-in with the authenticator code.

### Example
```dart
import 'package:hm_api/api.dart';

final api_instance = DeskApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deskTotpVerifyBody = DeskTotpVerifyBody(); // DeskTotpVerifyBody | 

try {
    final result = api_instance.verifyDeskTotp(idempotencyKey, deskTotpVerifyBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->verifyDeskTotp: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **deskTotpVerifyBody** | [**DeskTotpVerifyBody**](DeskTotpVerifyBody.md)|  | [optional] 

### Return type

[**SessionGranted**](SessionGranted.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

