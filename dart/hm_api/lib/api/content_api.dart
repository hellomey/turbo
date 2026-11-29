//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class ContentApi {
  ContentApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Performs an HTTP 'GET /v1/topics/{topicId}/lesson' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [String] topicId (required):
  Future<Response> getLessonWithHttpInfo(String topicId,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/topics/{topicId}/lesson'
      .replaceAll('{topicId}', topicId);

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

  /// Parameters:
  ///
  /// * [String] topicId (required):
  Future<Lesson?> getLesson(String topicId,) async {
    final response = await getLessonWithHttpInfo(topicId,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'Lesson',) as Lesson;
    
    }
    return null;
  }

  /// One lesson with its source. Role REVIEWER or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] lessonId (required):
  Future<Response> lessonForReviewWithHttpInfo(String lessonId,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/review/lessons/{lessonId}'
      .replaceAll('{lessonId}', lessonId);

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

  /// One lesson with its source. Role REVIEWER or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [String] lessonId (required):
  Future<LessonForReview?> lessonForReview(String lessonId,) async {
    final response = await lessonForReviewWithHttpInfo(lessonId,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'LessonForReview',) as LessonForReview;
    
    }
    return null;
  }

  /// Offline packs for an exam with SHA-256 checksums (§39). Free users: free packs only.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] examCode (required):
  Future<Response> listContentPacksWithHttpInfo(String examCode,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/content/packs';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

      queryParams.addAll(_queryParams('', 'examCode', examCode));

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

  /// Offline packs for an exam with SHA-256 checksums (§39). Free users: free packs only.
  ///
  /// Parameters:
  ///
  /// * [String] examCode (required):
  Future<ContentPackList?> listContentPacks(String examCode,) async {
    final response = await listContentPacksWithHttpInfo(examCode,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ContentPackList',) as ContentPackList;
    
    }
    return null;
  }

  /// One question with its marked answer and source. Role REVIEWER or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] questionId (required):
  Future<Response> questionForReviewWithHttpInfo(String questionId,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/review/questions/{questionId}'
      .replaceAll('{questionId}', questionId);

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

  /// One question with its marked answer and source. Role REVIEWER or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [String] questionId (required):
  Future<QuestionForReview?> questionForReview(String questionId,) async {
    final response = await questionForReviewWithHttpInfo(questionId,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'QuestionForReview',) as QuestionForReview;
    
    }
    return null;
  }

  /// Report a problem with a question (§19.4 Q34). Goes to the content fix loop.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] questionId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [QuestionReportBody] questionReportBody:
  Future<Response> reportQuestionWithHttpInfo(String questionId, String idempotencyKey, { QuestionReportBody? questionReportBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/questions/{questionId}/reports'
      .replaceAll('{questionId}', questionId);

    // ignore: prefer_final_locals
    Object? postBody = questionReportBody;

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

  /// Report a problem with a question (§19.4 Q34). Goes to the content fix loop.
  ///
  /// Parameters:
  ///
  /// * [String] questionId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [QuestionReportBody] questionReportBody:
  Future<QuestionReportAck?> reportQuestion(String questionId, String idempotencyKey, { QuestionReportBody? questionReportBody, }) async {
    final response = await reportQuestionWithHttpInfo(questionId, idempotencyKey,  questionReportBody: questionReportBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'QuestionReportAck',) as QuestionReportAck;
    
    }
    return null;
  }

  /// Verify (publishes), send back with a note, or reject with a note. Role REVIEWER or ADMIN. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ReviewDecisionBody] reviewDecisionBody:
  Future<Response> reviewDecideWithHttpInfo(String idempotencyKey, { ReviewDecisionBody? reviewDecisionBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/review/decisions';

    // ignore: prefer_final_locals
    Object? postBody = reviewDecisionBody;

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

  /// Verify (publishes), send back with a note, or reject with a note. Role REVIEWER or ADMIN. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ReviewDecisionBody] reviewDecisionBody:
  Future<ReviewDecisionResult?> reviewDecide(String idempotencyKey, { ReviewDecisionBody? reviewDecisionBody, }) async {
    final response = await reviewDecideWithHttpInfo(idempotencyKey,  reviewDecisionBody: reviewDecisionBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ReviewDecisionResult',) as ReviewDecisionResult;
    
    }
    return null;
  }

  /// Questions and lessons waiting for review, oldest first. Role REVIEWER or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [ReviewKind] kind:
  ///
  /// * [String] status:
  ///
  /// * [String] q:
  ///
  /// * [int] offset:
  ///
  /// * [int] limit:
  Future<Response> reviewQueueWithHttpInfo({ ReviewKind? kind, String? status, String? q, int? offset, int? limit, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/review/queue';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (kind != null) {
      queryParams.addAll(_queryParams('', 'kind', kind));
    }
    if (status != null) {
      queryParams.addAll(_queryParams('', 'status', status));
    }
    if (q != null) {
      queryParams.addAll(_queryParams('', 'q', q));
    }
    if (offset != null) {
      queryParams.addAll(_queryParams('', 'offset', offset));
    }
    if (limit != null) {
      queryParams.addAll(_queryParams('', 'limit', limit));
    }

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

  /// Questions and lessons waiting for review, oldest first. Role REVIEWER or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [ReviewKind] kind:
  ///
  /// * [String] status:
  ///
  /// * [String] q:
  ///
  /// * [int] offset:
  ///
  /// * [int] limit:
  Future<ReviewQueuePage?> reviewQueue({ ReviewKind? kind, String? status, String? q, int? offset, int? limit, }) async {
    final response = await reviewQueueWithHttpInfo( kind: kind, status: status, q: q, offset: offset, limit: limit, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ReviewQueuePage',) as ReviewQueuePage;
    
    }
    return null;
  }

  /// Correction log: aspirants' Report a mistake, newest first. Role REVIEWER or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [ReportStatus] status:
  ///
  /// * [int] offset:
  ///
  /// * [int] limit:
  Future<Response> reviewReportsWithHttpInfo({ ReportStatus? status, int? offset, int? limit, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/review/reports';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (status != null) {
      queryParams.addAll(_queryParams('', 'status', status));
    }
    if (offset != null) {
      queryParams.addAll(_queryParams('', 'offset', offset));
    }
    if (limit != null) {
      queryParams.addAll(_queryParams('', 'limit', limit));
    }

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

  /// Correction log: aspirants' Report a mistake, newest first. Role REVIEWER or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [ReportStatus] status:
  ///
  /// * [int] offset:
  ///
  /// * [int] limit:
  Future<ReviewReportPage?> reviewReports({ ReportStatus? status, int? offset, int? limit, }) async {
    final response = await reviewReportsWithHttpInfo( status: status, offset: offset, limit: limit, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ReviewReportPage',) as ReviewReportPage;
    
    }
    return null;
  }

  /// Review Desk counts. Role REVIEWER or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> reviewSummaryWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/review/summary';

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

  /// Review Desk counts. Role REVIEWER or ADMIN.
  Future<ReviewSummary?> reviewSummary() async {
    final response = await reviewSummaryWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ReviewSummary',) as ReviewSummary;
    
    }
    return null;
  }

  /// Mark a report triaged, fixed or not a mistake. Role REVIEWER or ADMIN. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] reportId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ReportStatusBody] reportStatusBody:
  Future<Response> setReportStatusWithHttpInfo(String reportId, String idempotencyKey, { ReportStatusBody? reportStatusBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/review/reports/{reportId}/status'
      .replaceAll('{reportId}', reportId);

    // ignore: prefer_final_locals
    Object? postBody = reportStatusBody;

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

  /// Mark a report triaged, fixed or not a mistake. Role REVIEWER or ADMIN. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] reportId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ReportStatusBody] reportStatusBody:
  Future<ReportStatusResult?> setReportStatus(String reportId, String idempotencyKey, { ReportStatusBody? reportStatusBody, }) async {
    final response = await setReportStatusWithHttpInfo(reportId, idempotencyKey,  reportStatusBody: reportStatusBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ReportStatusResult',) as ReportStatusResult;
    
    }
    return null;
  }

  /// Bulk import up to 200 questions as drafts. Invalid rows are skipped and reported. Never publishes. Role CREATOR or ADMIN. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [StudioImportBody] studioImportBody:
  Future<Response> studioImportWithHttpInfo(String idempotencyKey, { StudioImportBody? studioImportBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/studio/import';

    // ignore: prefer_final_locals
    Object? postBody = studioImportBody;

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

  /// Bulk import up to 200 questions as drafts. Invalid rows are skipped and reported. Never publishes. Role CREATOR or ADMIN. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [StudioImportBody] studioImportBody:
  Future<StudioImportResult?> studioImport(String idempotencyKey, { StudioImportBody? studioImportBody, }) async {
    final response = await studioImportWithHttpInfo(idempotencyKey,  studioImportBody: studioImportBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'StudioImportResult',) as StudioImportResult;
    
    }
    return null;
  }

  /// My questions and lessons, newest first. Role CREATOR or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] status:
  ///
  /// * [int] offset:
  ///
  /// * [int] limit:
  Future<Response> studioItemsWithHttpInfo({ String? status, int? offset, int? limit, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/studio/items';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (status != null) {
      queryParams.addAll(_queryParams('', 'status', status));
    }
    if (offset != null) {
      queryParams.addAll(_queryParams('', 'offset', offset));
    }
    if (limit != null) {
      queryParams.addAll(_queryParams('', 'limit', limit));
    }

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

  /// My questions and lessons, newest first. Role CREATOR or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [String] status:
  ///
  /// * [int] offset:
  ///
  /// * [int] limit:
  Future<StudioPage?> studioItems({ String? status, int? offset, int? limit, }) async {
    final response = await studioItemsWithHttpInfo( status: status, offset: offset, limit: limit, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'StudioPage',) as StudioPage;
    
    }
    return null;
  }

  /// One of my lessons for editing. Role CREATOR or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] lessonId (required):
  Future<Response> studioLessonWithHttpInfo(String lessonId,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/studio/lessons/{lessonId}'
      .replaceAll('{lessonId}', lessonId);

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

  /// One of my lessons for editing. Role CREATOR or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [String] lessonId (required):
  Future<LessonForReview?> studioLesson(String lessonId,) async {
    final response = await studioLessonWithHttpInfo(lessonId,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'LessonForReview',) as LessonForReview;
    
    }
    return null;
  }

  /// One of my questions for editing. Role CREATOR or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] questionId (required):
  Future<Response> studioQuestionWithHttpInfo(String questionId,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/studio/questions/{questionId}'
      .replaceAll('{questionId}', questionId);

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

  /// One of my questions for editing. Role CREATOR or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [String] questionId (required):
  Future<QuestionForReview?> studioQuestion(String questionId,) async {
    final response = await studioQuestionWithHttpInfo(questionId,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'QuestionForReview',) as QuestionForReview;
    
    }
    return null;
  }

  /// Create or edit a lesson draft; submit=true sends it for review. Role CREATOR or ADMIN. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SaveLessonBody] saveLessonBody:
  Future<Response> studioSaveLessonWithHttpInfo(String idempotencyKey, { SaveLessonBody? saveLessonBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/studio/lessons';

    // ignore: prefer_final_locals
    Object? postBody = saveLessonBody;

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

  /// Create or edit a lesson draft; submit=true sends it for review. Role CREATOR or ADMIN. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SaveLessonBody] saveLessonBody:
  Future<StudioSaved?> studioSaveLesson(String idempotencyKey, { SaveLessonBody? saveLessonBody, }) async {
    final response = await studioSaveLessonWithHttpInfo(idempotencyKey,  saveLessonBody: saveLessonBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'StudioSaved',) as StudioSaved;
    
    }
    return null;
  }

  /// Create (no id) or edit (id, drafts only) a question draft; submit=true sends it for review. Role CREATOR or ADMIN. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SaveQuestionBody] saveQuestionBody:
  Future<Response> studioSaveQuestionWithHttpInfo(String idempotencyKey, { SaveQuestionBody? saveQuestionBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/studio/questions';

    // ignore: prefer_final_locals
    Object? postBody = saveQuestionBody;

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

  /// Create (no id) or edit (id, drafts only) a question draft; submit=true sends it for review. Role CREATOR or ADMIN. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SaveQuestionBody] saveQuestionBody:
  Future<StudioSaved?> studioSaveQuestion(String idempotencyKey, { SaveQuestionBody? saveQuestionBody, }) async {
    final response = await studioSaveQuestionWithHttpInfo(idempotencyKey,  saveQuestionBody: saveQuestionBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'StudioSaved',) as StudioSaved;
    
    }
    return null;
  }

  /// Send a draft for review. Role CREATOR or ADMIN. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [StudioSubmitBody] studioSubmitBody:
  Future<Response> studioSubmitWithHttpInfo(String idempotencyKey, { StudioSubmitBody? studioSubmitBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/studio/submit';

    // ignore: prefer_final_locals
    Object? postBody = studioSubmitBody;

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

  /// Send a draft for review. Role CREATOR or ADMIN. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [StudioSubmitBody] studioSubmitBody:
  Future<StudioSaved?> studioSubmit(String idempotencyKey, { StudioSubmitBody? studioSubmitBody, }) async {
    final response = await studioSubmitWithHttpInfo(idempotencyKey,  studioSubmitBody: studioSubmitBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'StudioSaved',) as StudioSaved;
    
    }
    return null;
  }

  /// Studio counts for my items (all items for Admin). Role CREATOR or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> studioSummaryWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/studio/summary';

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

  /// Studio counts for my items (all items for Admin). Role CREATOR or ADMIN.
  Future<StudioCounts?> studioSummary() async {
    final response = await studioSummaryWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'StudioCounts',) as StudioCounts;
    
    }
    return null;
  }

  /// Topics of an exam, for the editor's topic picker. Role CREATOR or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] examCode (required):
  Future<Response> studioTopicsWithHttpInfo(String examCode,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/studio/topics';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

      queryParams.addAll(_queryParams('', 'examCode', examCode));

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

  /// Topics of an exam, for the editor's topic picker. Role CREATOR or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [String] examCode (required):
  Future<StudioTopics?> studioTopics(String examCode,) async {
    final response = await studioTopicsWithHttpInfo(examCode,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'StudioTopics',) as StudioTopics;
    
    }
    return null;
  }
}
