//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class BillingApi {
  BillingApi([ApiClient? apiClient])
      : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Stop auto-renew in one tap. No further charges; the time already paid for stays. Safe to repeat.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] id (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> cancelSubscriptionWithHttpInfo(
    String id,
    String idempotencyKey,
  ) async {
    // ignore: prefer_const_declarations
    final path =
        r'/v1/billing/subscriptions/{id}/cancel'.replaceAll('{id}', id);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>[];

    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Stop auto-renew in one tap. No further charges; the time already paid for stays. Safe to repeat.
  ///
  /// Parameters:
  ///
  /// * [String] id (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<MySubscription?> cancelSubscription(
    String id,
    String idempotencyKey,
  ) async {
    final response = await cancelSubscriptionWithHttpInfo(
      id,
      idempotencyKey,
    );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty &&
        response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(
        await _decodeBodyBytes(response),
        'MySubscription',
      ) as MySubscription;
    }
    return null;
  }

  /// INSTITUTION_ADMIN of this institution, or ADMIN. Creates a Razorpay order for seats x months at the Desk seat price (never an amount from the app). The plan stays pending, with no seats, until the payment is confirmed; then it starts and a GST invoice is issued to the institution. The buyer gets no Pro.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] institutionId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SeatPlanCheckoutBody] seatPlanCheckoutBody:
  Future<Response> checkoutSeatPlanWithHttpInfo(
    String institutionId,
    String idempotencyKey, {
    SeatPlanCheckoutBody? seatPlanCheckoutBody,
  }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/institutes/{institutionId}/seat-plans/checkout'
        .replaceAll('{institutionId}', institutionId);

    // ignore: prefer_final_locals
    Object? postBody = seatPlanCheckoutBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>['application/json'];

    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// INSTITUTION_ADMIN of this institution, or ADMIN. Creates a Razorpay order for seats x months at the Desk seat price (never an amount from the app). The plan stays pending, with no seats, until the payment is confirmed; then it starts and a GST invoice is issued to the institution. The buyer gets no Pro.
  ///
  /// Parameters:
  ///
  /// * [String] institutionId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SeatPlanCheckoutBody] seatPlanCheckoutBody:
  Future<SeatPlanCheckout?> checkoutSeatPlan(
    String institutionId,
    String idempotencyKey, {
    SeatPlanCheckoutBody? seatPlanCheckoutBody,
  }) async {
    final response = await checkoutSeatPlanWithHttpInfo(
      institutionId,
      idempotencyKey,
      seatPlanCheckoutBody: seatPlanCheckoutBody,
    );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty &&
        response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(
        await _decodeBodyBytes(response),
        'SeatPlanCheckout',
      ) as SeatPlanCheckout;
    }
    return null;
  }

  /// A 10 minute signed link to the printable invoice page, so the phone's browser can open it.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] id (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> createInvoiceLinkWithHttpInfo(
    String id,
    String idempotencyKey,
  ) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/me/invoices/{id}/link'.replaceAll('{id}', id);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>[];

    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// A 10 minute signed link to the printable invoice page, so the phone's browser can open it.
  ///
  /// Parameters:
  ///
  /// * [String] id (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<InvoiceLink?> createInvoiceLink(
    String id,
    String idempotencyKey,
  ) async {
    final response = await createInvoiceLinkWithHttpInfo(
      id,
      idempotencyKey,
    );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty &&
        response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(
        await _decodeBodyBytes(response),
        'InvoiceLink',
      ) as InvoiceLink;
    }
    return null;
  }

  /// Creates a Razorpay order for one product. The amount comes from the server's catalogue, never the app.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [CreateOrderBody] createOrderBody:
  Future<Response> createOrderWithHttpInfo(
    String idempotencyKey, {
    CreateOrderBody? createOrderBody,
  }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/billing/orders';

    // ignore: prefer_final_locals
    Object? postBody = createOrderBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>['application/json'];

    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Creates a Razorpay order for one product. The amount comes from the server's catalogue, never the app.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [CreateOrderBody] createOrderBody:
  Future<CheckoutOrder?> createOrder(
    String idempotencyKey, {
    CreateOrderBody? createOrderBody,
  }) async {
    final response = await createOrderWithHttpInfo(
      idempotencyKey,
      createOrderBody: createOrderBody,
    );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty &&
        response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(
        await _decodeBodyBytes(response),
        'CheckoutOrder',
      ) as CheckoutOrder;
    }
    return null;
  }

  /// Starts an auto-renewing plan (Razorpay subscription; UPI Autopay or card mandate). The amount is the server's price. Returns the Checkout parameters and the mandate terms to show first. One live subscription per kind.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [CreateSubscriptionBody] createSubscriptionBody:
  Future<Response> createSubscriptionWithHttpInfo(
    String idempotencyKey, {
    CreateSubscriptionBody? createSubscriptionBody,
  }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/billing/subscriptions';

    // ignore: prefer_final_locals
    Object? postBody = createSubscriptionBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>['application/json'];

    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Starts an auto-renewing plan (Razorpay subscription; UPI Autopay or card mandate). The amount is the server's price. Returns the Checkout parameters and the mandate terms to show first. One live subscription per kind.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [CreateSubscriptionBody] createSubscriptionBody:
  Future<SubscriptionCheckout?> createSubscription(
    String idempotencyKey, {
    CreateSubscriptionBody? createSubscriptionBody,
  }) async {
    final response = await createSubscriptionWithHttpInfo(
      idempotencyKey,
      createSubscriptionBody: createSubscriptionBody,
    );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty &&
        response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(
        await _decodeBodyBytes(response),
        'SubscriptionCheckout',
      ) as SubscriptionCheckout;
    }
    return null;
  }

  /// One of my GST invoices as JSON. Someone else's id is NOT_FOUND.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] id (required):
  Future<Response> getMyInvoiceWithHttpInfo(
    String id,
  ) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/me/invoices/{id}'.replaceAll('{id}', id);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];

    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// One of my GST invoices as JSON. Someone else's id is NOT_FOUND.
  ///
  /// Parameters:
  ///
  /// * [String] id (required):
  Future<InvoiceView?> getMyInvoice(
    String id,
  ) async {
    final response = await getMyInvoiceWithHttpInfo(
      id,
    );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty &&
        response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(
        await _decodeBodyBytes(response),
        'InvoiceView',
      ) as InvoiceView;
    }
    return null;
  }

  /// My plan, Pro end date, Sparks balance and receipts.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> getMySubscriptionWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/me/subscription';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];

    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// My plan, Pro end date, Sparks balance and receipts.
  Future<MySubscription?> getMySubscription() async {
    final response = await getMySubscriptionWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty &&
        response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(
        await _decodeBodyBytes(response),
        'MySubscription',
      ) as MySubscription;
    }
    return null;
  }

  /// Desk Finance: payments, newest first, with totals. Role FINANCE or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> listDeskPaymentsWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/payments';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];

    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Desk Finance: payments, newest first, with totals. Role FINANCE or ADMIN.
  Future<DeskPaymentList?> listDeskPayments() async {
    final response = await listDeskPaymentsWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty &&
        response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(
        await _decodeBodyBytes(response),
        'DeskPaymentList',
      ) as DeskPaymentList;
    }
    return null;
  }

  /// Desk Finance plans and prices: every product, switched off ones too, with the GST note. Role FINANCE or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> listDeskProductsWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/billing/products';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];

    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Desk Finance plans and prices: every product, switched off ones too, with the GST note. Role FINANCE or ADMIN.
  Future<DeskProductList?> listDeskProducts() async {
    final response = await listDeskProductsWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty &&
        response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(
        await _decodeBodyBytes(response),
        'DeskProductList',
      ) as DeskProductList;
    }
    return null;
  }

  /// My GST invoices, newest first. A refunded one carries its credit note.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> listMyInvoicesWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/me/invoices';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];

    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// My GST invoices, newest first. A refunded one carries its credit note.
  Future<InvoiceList?> listMyInvoices() async {
    final response = await listMyInvoicesWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty &&
        response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(
        await _decodeBodyBytes(response),
        'InvoiceList',
      ) as InvoiceList;
    }
    return null;
  }

  /// What can be bought, with GST-included prices in paise.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> listProductsWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/billing/products';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];

    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// What can be bought, with GST-included prices in paise.
  Future<ProductList?> listProducts() async {
    final response = await listProductsWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty &&
        response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(
        await _decodeBodyBytes(response),
        'ProductList',
      ) as ProductList;
    }
    return null;
  }

  /// Razorpay events (payment.captured, payment.failed, refund.processed, subscription.*). The source of truth for payments.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] xRazorpaySignature (required):
  ///
  /// * [Map<String, Object>] requestBody:
  Future<Response> razorpayWebhookWithHttpInfo(
    String xRazorpaySignature, {
    Map<String, Object>? requestBody,
  }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/webhooks/razorpay';

    // ignore: prefer_final_locals
    Object? postBody = requestBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'x-razorpay-signature'] =
        parameterToString(xRazorpaySignature);

    const contentTypes = <String>['application/json'];

    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Razorpay events (payment.captured, payment.failed, refund.processed, subscription.*). The source of truth for payments.
  ///
  /// Parameters:
  ///
  /// * [String] xRazorpaySignature (required):
  ///
  /// * [Map<String, Object>] requestBody:
  Future<RazorpayWebhookAck?> razorpayWebhook(
    String xRazorpaySignature, {
    Map<String, Object>? requestBody,
  }) async {
    final response = await razorpayWebhookWithHttpInfo(
      xRazorpaySignature,
      requestBody: requestBody,
    );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty &&
        response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(
        await _decodeBodyBytes(response),
        'RazorpayWebhookAck',
      ) as RazorpayWebhookAck;
    }
    return null;
  }

  /// Edit a product's title, description, badge, price or on/off. Role ADMIN. A price change needs `confirm` = the product code. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] productId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [UpdateProductBody] updateProductBody:
  Future<Response> updateDeskProductWithHttpInfo(
    String productId,
    String idempotencyKey, {
    UpdateProductBody? updateProductBody,
  }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/billing/products/{productId}'
        .replaceAll('{productId}', productId);

    // ignore: prefer_final_locals
    Object? postBody = updateProductBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>['application/json'];

    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Edit a product's title, description, badge, price or on/off. Role ADMIN. A price change needs `confirm` = the product code. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] productId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [UpdateProductBody] updateProductBody:
  Future<DeskProduct?> updateDeskProduct(
    String productId,
    String idempotencyKey, {
    UpdateProductBody? updateProductBody,
  }) async {
    final response = await updateDeskProductWithHttpInfo(
      productId,
      idempotencyKey,
      updateProductBody: updateProductBody,
    );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty &&
        response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(
        await _decodeBodyBytes(response),
        'DeskProduct',
      ) as DeskProduct;
    }
    return null;
  }

  /// Checks Razorpay's payment signature and grants the product. Safe to repeat; the webhook grants it too.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] orderId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [VerifyPaymentBody] verifyPaymentBody:
  Future<Response> verifyPaymentWithHttpInfo(
    String orderId,
    String idempotencyKey, {
    VerifyPaymentBody? verifyPaymentBody,
  }) async {
    // ignore: prefer_const_declarations
    final path =
        r'/v1/billing/orders/{orderId}/verify'.replaceAll('{orderId}', orderId);

    // ignore: prefer_final_locals
    Object? postBody = verifyPaymentBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>['application/json'];

    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Checks Razorpay's payment signature and grants the product. Safe to repeat; the webhook grants it too.
  ///
  /// Parameters:
  ///
  /// * [String] orderId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [VerifyPaymentBody] verifyPaymentBody:
  Future<VerifyResult?> verifyPayment(
    String orderId,
    String idempotencyKey, {
    VerifyPaymentBody? verifyPaymentBody,
  }) async {
    final response = await verifyPaymentWithHttpInfo(
      orderId,
      idempotencyKey,
      verifyPaymentBody: verifyPaymentBody,
    );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty &&
        response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(
        await _decodeBodyBytes(response),
        'VerifyResult',
      ) as VerifyResult;
    }
    return null;
  }

  /// Checks Razorpay's signature (payment_id|subscription_id) after Checkout. Grants the first charge once it is captured; otherwise the webhook does.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] id (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [VerifyPaymentBody] verifyPaymentBody:
  Future<Response> verifySubscriptionWithHttpInfo(
    String id,
    String idempotencyKey, {
    VerifyPaymentBody? verifyPaymentBody,
  }) async {
    // ignore: prefer_const_declarations
    final path =
        r'/v1/billing/subscriptions/{id}/verify'.replaceAll('{id}', id);

    // ignore: prefer_final_locals
    Object? postBody = verifyPaymentBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>['application/json'];

    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Checks Razorpay's signature (payment_id|subscription_id) after Checkout. Grants the first charge once it is captured; otherwise the webhook does.
  ///
  /// Parameters:
  ///
  /// * [String] id (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [VerifyPaymentBody] verifyPaymentBody:
  Future<SubscriptionVerifyResult?> verifySubscription(
    String id,
    String idempotencyKey, {
    VerifyPaymentBody? verifyPaymentBody,
  }) async {
    final response = await verifySubscriptionWithHttpInfo(
      id,
      idempotencyKey,
      verifyPaymentBody: verifyPaymentBody,
    );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty &&
        response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(
        await _decodeBodyBytes(response),
        'SubscriptionVerifyResult',
      ) as SubscriptionVerifyResult;
    }
    return null;
  }

  /// Printable plain HTML invoice for a link token.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] token (required):
  Future<Response> viewInvoiceDocumentWithHttpInfo(
    String token,
  ) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/invoices/doc/{token}'.replaceAll('{token}', token);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];

    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Printable plain HTML invoice for a link token.
  ///
  /// Parameters:
  ///
  /// * [String] token (required):
  Future<String?> viewInvoiceDocument(
    String token,
  ) async {
    final response = await viewInvoiceDocumentWithHttpInfo(
      token,
    );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty &&
        response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(
        await _decodeBodyBytes(response),
        'String',
      ) as String;
    }
    return null;
  }
}
