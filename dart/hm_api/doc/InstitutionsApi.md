# hm_api.api.InstitutionsApi

## Load the API package
```dart
import 'package:hm_api/api.dart';
```

All URIs are relative to *https://api.heymey.app*

Method | HTTP request | Description
------------- | ------------- | -------------
[**addDeskInstitutionAdmin**](InstitutionsApi.md#adddeskinstitutionadmin) | **POST** /v1/desk/institutions/{institutionId}/admins | Role ADMIN. Make a person an admin of this institution only. Audited.
[**cancelDeskSeatPlan**](InstitutionsApi.md#canceldeskseatplan) | **POST** /v1/desk/institutions/{institutionId}/seat-plans/{planId}/cancel | Role ADMIN. Cancel a seat plan: its seats are removed and their Pro from the seat is revoked. Audited.
[**checkoutSeatPlan**](InstitutionsApi.md#checkoutseatplan) | **POST** /v1/institutes/{institutionId}/seat-plans/checkout | INSTITUTION_ADMIN of this institution, or ADMIN. Creates a Razorpay order for seats x months at the Desk seat price (never an amount from the app). The plan stays pending, with no seats, until the payment is confirmed; then it starts and a GST invoice is issued to the institution. The buyer gets no Pro.
[**createDeskBatch**](InstitutionsApi.md#createdeskbatch) | **POST** /v1/desk/institutions/{institutionId}/batches | Create a batch with its first invite code. ADMIN, or an INSTITUTION_ADMIN of this institution. Audited.
[**createDeskInstitution**](InstitutionsApi.md#createdeskinstitution) | **POST** /v1/desk/institutions | Role ADMIN. Create an institution. Audited.
[**createDeskSeatPlan**](InstitutionsApi.md#createdeskseatplan) | **POST** /v1/desk/institutions/{institutionId}/seat-plans | Role ADMIN. Record a seat plan after an invoice or offline payment. Audited. Price falls back to seats x the Desk default seat price.
[**exportDeskBatchProgress**](InstitutionsApi.md#exportdeskbatchprogress) | **GET** /v1/desk/institutions/{institutionId}/batches/{batchId}/export | The same progress as plain-text CSV: consenting learners only, display names only. Audited.
[**getDeskBatchProgress**](InstitutionsApi.md#getdeskbatchprogress) | **GET** /v1/desk/institutions/{institutionId}/batches/{batchId}/progress | This week's batch totals and one row per learner who agreed to share. Display names only. Audited.
[**getDeskInstitution**](InstitutionsApi.md#getdeskinstitution) | **GET** /v1/desk/institutions/{institutionId} | Batches, seat plans, seat usage and admins. ADMIN, or an INSTITUTION_ADMIN of this institution.
[**getMyInstitute**](InstitutionsApi.md#getmyinstitute) | **GET** /v1/me/institute | My institute batch and what it can see, or null when I am not in one.
[**joinInstitute**](InstitutionsApi.md#joininstitute) | **POST** /v1/institutes/join | Join a batch with an institute code. Needs consent = true and the current notice version. Sharing starts only now.
[**leaveInstitute**](InstitutionsApi.md#leaveinstitute) | **POST** /v1/me/institute/leave | Leave my institute batch. Sharing stops at once and the institute seat's Pro ends.
[**listDeskInstitutions**](InstitutionsApi.md#listdeskinstitutions) | **GET** /v1/desk/institutions | ADMIN: every institution. INSTITUTION_ADMIN: only the institutions they administer.
[**previewInstituteCode**](InstitutionsApi.md#previewinstitutecode) | **POST** /v1/institutes/preview | Look up an institute code: which institute and batch it is for, and exactly what would be shared. Nothing is joined.
[**removeDeskInstitutionAdmin**](InstitutionsApi.md#removedeskinstitutionadmin) | **POST** /v1/desk/institutions/{institutionId}/admins/{userId}/remove | Role ADMIN. Take away a person's admin access to this institution. Audited.
[**removeDeskSeat**](InstitutionsApi.md#removedeskseat) | **POST** /v1/desk/institutions/{institutionId}/seats/{seatId}/remove | Remove a learner's seat. ADMIN, or an INSTITUTION_ADMIN of this institution. Sharing stops and the seat's Pro is revoked. Audited.
[**rotateDeskBatchInvite**](InstitutionsApi.md#rotatedeskbatchinvite) | **POST** /v1/desk/institutions/{institutionId}/batches/{batchId}/invite | Make a new invite code for a batch. The old one stops working. Audited.
[**updateDeskBatch**](InstitutionsApi.md#updatedeskbatch) | **POST** /v1/desk/institutions/{institutionId}/batches/{batchId} | Rename, change the exam date, or archive a batch. Archiving revokes its invite code. Audited.
[**updateDeskInstitution**](InstitutionsApi.md#updatedeskinstitution) | **POST** /v1/desk/institutions/{institutionId} | Role ADMIN. Edit contact details or suspend or reactivate. Suspending ends no seat; it stops new joins. Audited.


# **addDeskInstitutionAdmin**
> InstitutionOk addDeskInstitutionAdmin(institutionId, idempotencyKey, addInstitutionAdminBody)

Role ADMIN. Make a person an admin of this institution only. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstitutionsApi();
final institutionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final addInstitutionAdminBody = AddInstitutionAdminBody(); // AddInstitutionAdminBody | 

try {
    final result = api_instance.addDeskInstitutionAdmin(institutionId, idempotencyKey, addInstitutionAdminBody);
    print(result);
} catch (e) {
    print('Exception when calling InstitutionsApi->addDeskInstitutionAdmin: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **institutionId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **addInstitutionAdminBody** | [**AddInstitutionAdminBody**](AddInstitutionAdminBody.md)|  | [optional] 

### Return type

[**InstitutionOk**](InstitutionOk.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **cancelDeskSeatPlan**
> InstitutionOk cancelDeskSeatPlan(institutionId, planId, idempotencyKey)

Role ADMIN. Cancel a seat plan: its seats are removed and their Pro from the seat is revoked. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstitutionsApi();
final institutionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final planId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.cancelDeskSeatPlan(institutionId, planId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling InstitutionsApi->cancelDeskSeatPlan: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **institutionId** | **String**|  | 
 **planId** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**InstitutionOk**](InstitutionOk.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **checkoutSeatPlan**
> SeatPlanCheckout checkoutSeatPlan(institutionId, idempotencyKey, seatPlanCheckoutBody)

INSTITUTION_ADMIN of this institution, or ADMIN. Creates a Razorpay order for seats x months at the Desk seat price (never an amount from the app). The plan stays pending, with no seats, until the payment is confirmed; then it starts and a GST invoice is issued to the institution. The buyer gets no Pro.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstitutionsApi();
final institutionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final seatPlanCheckoutBody = SeatPlanCheckoutBody(); // SeatPlanCheckoutBody | 

try {
    final result = api_instance.checkoutSeatPlan(institutionId, idempotencyKey, seatPlanCheckoutBody);
    print(result);
} catch (e) {
    print('Exception when calling InstitutionsApi->checkoutSeatPlan: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **institutionId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **seatPlanCheckoutBody** | [**SeatPlanCheckoutBody**](SeatPlanCheckoutBody.md)|  | [optional] 

### Return type

[**SeatPlanCheckout**](SeatPlanCheckout.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **createDeskBatch**
> InstituteBatch createDeskBatch(institutionId, idempotencyKey, createBatchBody)

Create a batch with its first invite code. ADMIN, or an INSTITUTION_ADMIN of this institution. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstitutionsApi();
final institutionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final createBatchBody = CreateBatchBody(); // CreateBatchBody | 

try {
    final result = api_instance.createDeskBatch(institutionId, idempotencyKey, createBatchBody);
    print(result);
} catch (e) {
    print('Exception when calling InstitutionsApi->createDeskBatch: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **institutionId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **createBatchBody** | [**CreateBatchBody**](CreateBatchBody.md)|  | [optional] 

### Return type

[**InstituteBatch**](InstituteBatch.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **createDeskInstitution**
> InstitutionDetail createDeskInstitution(idempotencyKey, createInstitutionBody)

Role ADMIN. Create an institution. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstitutionsApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final createInstitutionBody = CreateInstitutionBody(); // CreateInstitutionBody | 

try {
    final result = api_instance.createDeskInstitution(idempotencyKey, createInstitutionBody);
    print(result);
} catch (e) {
    print('Exception when calling InstitutionsApi->createDeskInstitution: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **createInstitutionBody** | [**CreateInstitutionBody**](CreateInstitutionBody.md)|  | [optional] 

### Return type

[**InstitutionDetail**](InstitutionDetail.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **createDeskSeatPlan**
> SeatPlanRow createDeskSeatPlan(institutionId, idempotencyKey, createSeatPlanBody)

Role ADMIN. Record a seat plan after an invoice or offline payment. Audited. Price falls back to seats x the Desk default seat price.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstitutionsApi();
final institutionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final createSeatPlanBody = CreateSeatPlanBody(); // CreateSeatPlanBody | 

try {
    final result = api_instance.createDeskSeatPlan(institutionId, idempotencyKey, createSeatPlanBody);
    print(result);
} catch (e) {
    print('Exception when calling InstitutionsApi->createDeskSeatPlan: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **institutionId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **createSeatPlanBody** | [**CreateSeatPlanBody**](CreateSeatPlanBody.md)|  | [optional] 

### Return type

[**SeatPlanRow**](SeatPlanRow.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **exportDeskBatchProgress**
> BatchProgressExport exportDeskBatchProgress(institutionId, batchId)

The same progress as plain-text CSV: consenting learners only, display names only. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstitutionsApi();
final institutionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final batchId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.exportDeskBatchProgress(institutionId, batchId);
    print(result);
} catch (e) {
    print('Exception when calling InstitutionsApi->exportDeskBatchProgress: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **institutionId** | **String**|  | 
 **batchId** | **String**|  | 

### Return type

[**BatchProgressExport**](BatchProgressExport.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getDeskBatchProgress**
> BatchProgress getDeskBatchProgress(institutionId, batchId)

This week's batch totals and one row per learner who agreed to share. Display names only. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstitutionsApi();
final institutionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final batchId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.getDeskBatchProgress(institutionId, batchId);
    print(result);
} catch (e) {
    print('Exception when calling InstitutionsApi->getDeskBatchProgress: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **institutionId** | **String**|  | 
 **batchId** | **String**|  | 

### Return type

[**BatchProgress**](BatchProgress.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getDeskInstitution**
> InstitutionDetail getDeskInstitution(institutionId)

Batches, seat plans, seat usage and admins. ADMIN, or an INSTITUTION_ADMIN of this institution.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstitutionsApi();
final institutionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.getDeskInstitution(institutionId);
    print(result);
} catch (e) {
    print('Exception when calling InstitutionsApi->getDeskInstitution: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **institutionId** | **String**|  | 

### Return type

[**InstitutionDetail**](InstitutionDetail.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getMyInstitute**
> MyInstituteResponse getMyInstitute()

My institute batch and what it can see, or null when I am not in one.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstitutionsApi();

try {
    final result = api_instance.getMyInstitute();
    print(result);
} catch (e) {
    print('Exception when calling InstitutionsApi->getMyInstitute: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**MyInstituteResponse**](MyInstituteResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **joinInstitute**
> MyInstituteResponse joinInstitute(idempotencyKey, joinInstituteBody)

Join a batch with an institute code. Needs consent = true and the current notice version. Sharing starts only now.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstitutionsApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final joinInstituteBody = JoinInstituteBody(); // JoinInstituteBody | 

try {
    final result = api_instance.joinInstitute(idempotencyKey, joinInstituteBody);
    print(result);
} catch (e) {
    print('Exception when calling InstitutionsApi->joinInstitute: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **joinInstituteBody** | [**JoinInstituteBody**](JoinInstituteBody.md)|  | [optional] 

### Return type

[**MyInstituteResponse**](MyInstituteResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **leaveInstitute**
> LeaveInstituteResult leaveInstitute(idempotencyKey)

Leave my institute batch. Sharing stops at once and the institute seat's Pro ends.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstitutionsApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.leaveInstitute(idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling InstitutionsApi->leaveInstitute: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 

### Return type

[**LeaveInstituteResult**](LeaveInstituteResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listDeskInstitutions**
> InstitutionList listDeskInstitutions()

ADMIN: every institution. INSTITUTION_ADMIN: only the institutions they administer.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstitutionsApi();

try {
    final result = api_instance.listDeskInstitutions();
    print(result);
} catch (e) {
    print('Exception when calling InstitutionsApi->listDeskInstitutions: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**InstitutionList**](InstitutionList.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **previewInstituteCode**
> InstitutePreview previewInstituteCode(instituteCodeBody)

Look up an institute code: which institute and batch it is for, and exactly what would be shared. Nothing is joined.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstitutionsApi();
final instituteCodeBody = InstituteCodeBody(); // InstituteCodeBody | 

try {
    final result = api_instance.previewInstituteCode(instituteCodeBody);
    print(result);
} catch (e) {
    print('Exception when calling InstitutionsApi->previewInstituteCode: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **instituteCodeBody** | [**InstituteCodeBody**](InstituteCodeBody.md)|  | [optional] 

### Return type

[**InstitutePreview**](InstitutePreview.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **removeDeskInstitutionAdmin**
> InstitutionOk removeDeskInstitutionAdmin(institutionId, userId, idempotencyKey)

Role ADMIN. Take away a person's admin access to this institution. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstitutionsApi();
final institutionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final userId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.removeDeskInstitutionAdmin(institutionId, userId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling InstitutionsApi->removeDeskInstitutionAdmin: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **institutionId** | **String**|  | 
 **userId** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**InstitutionOk**](InstitutionOk.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **removeDeskSeat**
> InstitutionOk removeDeskSeat(institutionId, seatId, idempotencyKey)

Remove a learner's seat. ADMIN, or an INSTITUTION_ADMIN of this institution. Sharing stops and the seat's Pro is revoked. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstitutionsApi();
final institutionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final seatId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.removeDeskSeat(institutionId, seatId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling InstitutionsApi->removeDeskSeat: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **institutionId** | **String**|  | 
 **seatId** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**InstitutionOk**](InstitutionOk.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **rotateDeskBatchInvite**
> InstituteBatch rotateDeskBatchInvite(institutionId, batchId, idempotencyKey, rotateInviteBody)

Make a new invite code for a batch. The old one stops working. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstitutionsApi();
final institutionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final batchId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final rotateInviteBody = RotateInviteBody(); // RotateInviteBody | 

try {
    final result = api_instance.rotateDeskBatchInvite(institutionId, batchId, idempotencyKey, rotateInviteBody);
    print(result);
} catch (e) {
    print('Exception when calling InstitutionsApi->rotateDeskBatchInvite: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **institutionId** | **String**|  | 
 **batchId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **rotateInviteBody** | [**RotateInviteBody**](RotateInviteBody.md)|  | [optional] 

### Return type

[**InstituteBatch**](InstituteBatch.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateDeskBatch**
> InstituteBatch updateDeskBatch(institutionId, batchId, idempotencyKey, updateBatchBody)

Rename, change the exam date, or archive a batch. Archiving revokes its invite code. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstitutionsApi();
final institutionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final batchId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final updateBatchBody = UpdateBatchBody(); // UpdateBatchBody | 

try {
    final result = api_instance.updateDeskBatch(institutionId, batchId, idempotencyKey, updateBatchBody);
    print(result);
} catch (e) {
    print('Exception when calling InstitutionsApi->updateDeskBatch: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **institutionId** | **String**|  | 
 **batchId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **updateBatchBody** | [**UpdateBatchBody**](UpdateBatchBody.md)|  | [optional] 

### Return type

[**InstituteBatch**](InstituteBatch.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateDeskInstitution**
> InstitutionDetail updateDeskInstitution(institutionId, idempotencyKey, updateInstitutionBody)

Role ADMIN. Edit contact details or suspend or reactivate. Suspending ends no seat; it stops new joins. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstitutionsApi();
final institutionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final updateInstitutionBody = UpdateInstitutionBody(); // UpdateInstitutionBody | 

try {
    final result = api_instance.updateDeskInstitution(institutionId, idempotencyKey, updateInstitutionBody);
    print(result);
} catch (e) {
    print('Exception when calling InstitutionsApi->updateDeskInstitution: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **institutionId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **updateInstitutionBody** | [**UpdateInstitutionBody**](UpdateInstitutionBody.md)|  | [optional] 

### Return type

[**InstitutionDetail**](InstitutionDetail.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

