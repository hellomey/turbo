# hm_api.api.RolesApi

## Load the API package
```dart
import 'package:hm_api/api.dart';
```

All URIs are relative to *https://api.heymey.app*

Method | HTTP request | Description
------------- | ------------- | -------------
[**getRoleMatrix**](RolesApi.md#getrolematrix) | **GET** /v1/desk/admin/role-permissions | Role definitions: the catalogue of permissions and what each role holds. Role ADMIN.
[**grantStaffRole**](RolesApi.md#grantstaffrole) | **POST** /v1/desk/admin/staff/grant | Admin Desk: give a Desk role by email. Creates the account if it has never signed in. Role ADMIN. Audited.
[**listStaff**](RolesApi.md#liststaff) | **GET** /v1/desk/admin/staff | Admin Desk: everyone with a Desk role and when each role was given. Role ADMIN.
[**resetStaffAuthenticator**](RolesApi.md#resetstaffauthenticator) | **POST** /v1/desk/admin/staff/reset-authenticator | Admin Desk: a staff member lost their phone. Removes their authenticator and signs them out; they set up a new one at next sign-in. Role ADMIN. Audited.
[**revokeStaffRole**](RolesApi.md#revokestaffrole) | **POST** /v1/desk/admin/staff/revoke | Admin Desk: take a Desk role away. The last Admin cannot be removed. Role ADMIN. Audited.
[**setRolePermissions**](RolesApi.md#setrolepermissions) | **POST** /v1/desk/admin/role-permissions | Replace what one role may do. Admin always keeps staff management and audit access. Role ADMIN. Audited with before and after.
[**setStaffEnabled**](RolesApi.md#setstaffenabled) | **POST** /v1/desk/admin/staff/status | Switch a staff member off or on. Switching off ends their Desk sessions. Never yourself, never the last Admin. Role ADMIN. Audited.


# **getRoleMatrix**
> RoleMatrix getRoleMatrix()

Role definitions: the catalogue of permissions and what each role holds. Role ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = RolesApi();

try {
    final result = api_instance.getRoleMatrix();
    print(result);
} catch (e) {
    print('Exception when calling RolesApi->getRoleMatrix: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**RoleMatrix**](RoleMatrix.md)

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

final api_instance = RolesApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final grantStaffRoleBody = GrantStaffRoleBody(); // GrantStaffRoleBody | 

try {
    final result = api_instance.grantStaffRole(idempotencyKey, grantStaffRoleBody);
    print(result);
} catch (e) {
    print('Exception when calling RolesApi->grantStaffRole: $e\n');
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

final api_instance = RolesApi();

try {
    final result = api_instance.listStaff();
    print(result);
} catch (e) {
    print('Exception when calling RolesApi->listStaff: $e\n');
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

final api_instance = RolesApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final resetStaffTotpBody = ResetStaffTotpBody(); // ResetStaffTotpBody | 

try {
    final result = api_instance.resetStaffAuthenticator(idempotencyKey, resetStaffTotpBody);
    print(result);
} catch (e) {
    print('Exception when calling RolesApi->resetStaffAuthenticator: $e\n');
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

final api_instance = RolesApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final revokeStaffRoleBody = RevokeStaffRoleBody(); // RevokeStaffRoleBody | 

try {
    final result = api_instance.revokeStaffRole(idempotencyKey, revokeStaffRoleBody);
    print(result);
} catch (e) {
    print('Exception when calling RolesApi->revokeStaffRole: $e\n');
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

# **setRolePermissions**
> RolePermissionsSet setRolePermissions(idempotencyKey, setRolePermissionsBody)

Replace what one role may do. Admin always keeps staff management and audit access. Role ADMIN. Audited with before and after.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = RolesApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final setRolePermissionsBody = SetRolePermissionsBody(); // SetRolePermissionsBody | 

try {
    final result = api_instance.setRolePermissions(idempotencyKey, setRolePermissionsBody);
    print(result);
} catch (e) {
    print('Exception when calling RolesApi->setRolePermissions: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **setRolePermissionsBody** | [**SetRolePermissionsBody**](SetRolePermissionsBody.md)|  | [optional] 

### Return type

[**RolePermissionsSet**](RolePermissionsSet.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **setStaffEnabled**
> StaffEnabledSet setStaffEnabled(idempotencyKey, setStaffEnabledBody)

Switch a staff member off or on. Switching off ends their Desk sessions. Never yourself, never the last Admin. Role ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = RolesApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final setStaffEnabledBody = SetStaffEnabledBody(); // SetStaffEnabledBody | 

try {
    final result = api_instance.setStaffEnabled(idempotencyKey, setStaffEnabledBody);
    print(result);
} catch (e) {
    print('Exception when calling RolesApi->setStaffEnabled: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **setStaffEnabledBody** | [**SetStaffEnabledBody**](SetStaffEnabledBody.md)|  | [optional] 

### Return type

[**StaffEnabledSet**](StaffEnabledSet.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

