# hm_api.api.BillingApi

## Load the API package
```dart
import 'package:hm_api/api.dart';
```

All URIs are relative to *https://api.heymey.app*

Method | HTTP request | Description
------------- | ------------- | -------------
[**createInvoiceLink**](BillingApi.md#createinvoicelink) | **POST** /v1/me/invoices/{id}/link | A 10 minute signed link to the printable invoice page, so the phone's browser can open it.
[**createOrder**](BillingApi.md#createorder) | **POST** /v1/billing/orders | Creates a Razorpay order for one product. The amount comes from the server's catalogue, never the app.
[**getMyInvoice**](BillingApi.md#getmyinvoice) | **GET** /v1/me/invoices/{id} | One of my GST invoices as JSON. Someone else's id is NOT_FOUND.
[**getMySubscription**](BillingApi.md#getmysubscription) | **GET** /v1/me/subscription | My plan, Pro end date, Sparks balance and receipts.
[**listDeskPayments**](BillingApi.md#listdeskpayments) | **GET** /v1/desk/payments | Desk Finance: payments, newest first, with totals. Role FINANCE or ADMIN.
[**listDeskProducts**](BillingApi.md#listdeskproducts) | **GET** /v1/desk/billing/products | Desk Finance plans and prices: every product, switched off ones too, with the GST note. Role FINANCE or ADMIN.
[**listMyInvoices**](BillingApi.md#listmyinvoices) | **GET** /v1/me/invoices | My GST invoices, newest first. A refunded one carries its credit note.
[**listProducts**](BillingApi.md#listproducts) | **GET** /v1/billing/products | What can be bought, with GST-included prices in paise.
[**razorpayWebhook**](BillingApi.md#razorpaywebhook) | **POST** /v1/webhooks/razorpay | Razorpay events (payment.captured, payment.failed, refund.processed). The source of truth for payments.
[**updateDeskProduct**](BillingApi.md#updatedeskproduct) | **POST** /v1/desk/billing/products/{productId} | Edit a product's title, description, badge, price or on/off. Role ADMIN. A price change needs `confirm` = the product code. Audited.
[**verifyPayment**](BillingApi.md#verifypayment) | **POST** /v1/billing/orders/{orderId}/verify | Checks Razorpay's payment signature and grants the product. Safe to repeat; the webhook grants it too.
[**viewInvoiceDocument**](BillingApi.md#viewinvoicedocument) | **GET** /v1/invoices/doc/{token} | Printable plain HTML invoice for a link token.


# **createInvoiceLink**
> InvoiceLink createInvoiceLink(id, idempotencyKey)

A 10 minute signed link to the printable invoice page, so the phone's browser can open it.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = BillingApi();
final id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.createInvoiceLink(id, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling BillingApi->createInvoiceLink: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**InvoiceLink**](InvoiceLink.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **createOrder**
> CheckoutOrder createOrder(idempotencyKey, createOrderBody)

Creates a Razorpay order for one product. The amount comes from the server's catalogue, never the app.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = BillingApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final createOrderBody = CreateOrderBody(); // CreateOrderBody | 

try {
    final result = api_instance.createOrder(idempotencyKey, createOrderBody);
    print(result);
} catch (e) {
    print('Exception when calling BillingApi->createOrder: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **createOrderBody** | [**CreateOrderBody**](CreateOrderBody.md)|  | [optional] 

### Return type

[**CheckoutOrder**](CheckoutOrder.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getMyInvoice**
> InvoiceView getMyInvoice(id)

One of my GST invoices as JSON. Someone else's id is NOT_FOUND.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = BillingApi();
final id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.getMyInvoice(id);
    print(result);
} catch (e) {
    print('Exception when calling BillingApi->getMyInvoice: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 

### Return type

[**InvoiceView**](InvoiceView.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getMySubscription**
> MySubscription getMySubscription()

My plan, Pro end date, Sparks balance and receipts.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = BillingApi();

try {
    final result = api_instance.getMySubscription();
    print(result);
} catch (e) {
    print('Exception when calling BillingApi->getMySubscription: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**MySubscription**](MySubscription.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listDeskPayments**
> DeskPaymentList listDeskPayments()

Desk Finance: payments, newest first, with totals. Role FINANCE or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = BillingApi();

try {
    final result = api_instance.listDeskPayments();
    print(result);
} catch (e) {
    print('Exception when calling BillingApi->listDeskPayments: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**DeskPaymentList**](DeskPaymentList.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listDeskProducts**
> DeskProductList listDeskProducts()

Desk Finance plans and prices: every product, switched off ones too, with the GST note. Role FINANCE or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = BillingApi();

try {
    final result = api_instance.listDeskProducts();
    print(result);
} catch (e) {
    print('Exception when calling BillingApi->listDeskProducts: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**DeskProductList**](DeskProductList.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listMyInvoices**
> InvoiceList listMyInvoices()

My GST invoices, newest first. A refunded one carries its credit note.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = BillingApi();

try {
    final result = api_instance.listMyInvoices();
    print(result);
} catch (e) {
    print('Exception when calling BillingApi->listMyInvoices: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**InvoiceList**](InvoiceList.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listProducts**
> ProductList listProducts()

What can be bought, with GST-included prices in paise.

### Example
```dart
import 'package:hm_api/api.dart';

final api_instance = BillingApi();

try {
    final result = api_instance.listProducts();
    print(result);
} catch (e) {
    print('Exception when calling BillingApi->listProducts: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**ProductList**](ProductList.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **razorpayWebhook**
> RazorpayWebhookAck razorpayWebhook(xRazorpaySignature, requestBody)

Razorpay events (payment.captured, payment.failed, refund.processed). The source of truth for payments.

### Example
```dart
import 'package:hm_api/api.dart';

final api_instance = BillingApi();
final xRazorpaySignature = xRazorpaySignature_example; // String | 
final requestBody = Map<String, Object>(); // Map<String, Object> | 

try {
    final result = api_instance.razorpayWebhook(xRazorpaySignature, requestBody);
    print(result);
} catch (e) {
    print('Exception when calling BillingApi->razorpayWebhook: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **xRazorpaySignature** | **String**|  | 
 **requestBody** | [**Map<String, Object>**](Object.md)|  | [optional] 

### Return type

[**RazorpayWebhookAck**](RazorpayWebhookAck.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateDeskProduct**
> DeskProduct updateDeskProduct(productId, idempotencyKey, updateProductBody)

Edit a product's title, description, badge, price or on/off. Role ADMIN. A price change needs `confirm` = the product code. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = BillingApi();
final productId = productId_example; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final updateProductBody = UpdateProductBody(); // UpdateProductBody | 

try {
    final result = api_instance.updateDeskProduct(productId, idempotencyKey, updateProductBody);
    print(result);
} catch (e) {
    print('Exception when calling BillingApi->updateDeskProduct: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **productId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **updateProductBody** | [**UpdateProductBody**](UpdateProductBody.md)|  | [optional] 

### Return type

[**DeskProduct**](DeskProduct.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **verifyPayment**
> VerifyResult verifyPayment(orderId, idempotencyKey, verifyPaymentBody)

Checks Razorpay's payment signature and grants the product. Safe to repeat; the webhook grants it too.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = BillingApi();
final orderId = orderId_example; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final verifyPaymentBody = VerifyPaymentBody(); // VerifyPaymentBody | 

try {
    final result = api_instance.verifyPayment(orderId, idempotencyKey, verifyPaymentBody);
    print(result);
} catch (e) {
    print('Exception when calling BillingApi->verifyPayment: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **orderId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **verifyPaymentBody** | [**VerifyPaymentBody**](VerifyPaymentBody.md)|  | [optional] 

### Return type

[**VerifyResult**](VerifyResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **viewInvoiceDocument**
> String viewInvoiceDocument(token)

Printable plain HTML invoice for a link token.

### Example
```dart
import 'package:hm_api/api.dart';

final api_instance = BillingApi();
final token = token_example; // String | 

try {
    final result = api_instance.viewInvoiceDocument(token);
    print(result);
} catch (e) {
    print('Exception when calling BillingApi->viewInvoiceDocument: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **token** | **String**|  | 

### Return type

**String**

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: text/html, application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

