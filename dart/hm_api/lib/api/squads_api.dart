//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class SquadsApi {
  SquadsApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Start a squad. I become its captain.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [CreateSquadBody] createSquadBody:
  Future<Response> createSquadWithHttpInfo(
    String idempotencyKey, {
    CreateSquadBody? createSquadBody,
  }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/squads';

    // ignore: prefer_final_locals
    Object? postBody = createSquadBody;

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

  /// Start a squad. I become its captain.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [CreateSquadBody] createSquadBody:
  Future<Squad?> createSquad(
    String idempotencyKey, {
    CreateSquadBody? createSquadBody,
  }) async {
    final response = await createSquadWithHttpInfo(
      idempotencyKey,
      createSquadBody: createSquadBody,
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
        'Squad',
      ) as Squad;
    }
    return null;
  }

  /// Open squads for me: near me (same district), for my exam, or all.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] scope:
  ///
  /// * [String] q:
  Future<Response> discoverSquadsWithHttpInfo({
    String? scope,
    String? q,
  }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/squads/discover';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (scope != null) {
      queryParams.addAll(_queryParams('', 'scope', scope));
    }
    if (q != null) {
      queryParams.addAll(_queryParams('', 'q', q));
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

  /// Open squads for me: near me (same district), for my exam, or all.
  ///
  /// Parameters:
  ///
  /// * [String] scope:
  ///
  /// * [String] q:
  Future<SquadList?> discoverSquads({
    String? scope,
    String? q,
  }) async {
    final response = await discoverSquadsWithHttpInfo(
      scope: scope,
      q: q,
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
        'SquadList',
      ) as SquadList;
    }
    return null;
  }

  /// Join an open squad, or any squad with its invite code.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [JoinSquadBody] joinSquadBody:
  Future<Response> joinSquadWithHttpInfo(
    String idempotencyKey, {
    JoinSquadBody? joinSquadBody,
  }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/squads/join';

    // ignore: prefer_final_locals
    Object? postBody = joinSquadBody;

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

  /// Join an open squad, or any squad with its invite code.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [JoinSquadBody] joinSquadBody:
  Future<Squad?> joinSquad(
    String idempotencyKey, {
    JoinSquadBody? joinSquadBody,
  }) async {
    final response = await joinSquadWithHttpInfo(
      idempotencyKey,
      joinSquadBody: joinSquadBody,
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
        'Squad',
      ) as Squad;
    }
    return null;
  }

  /// Leave a squad.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] squadId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> leaveSquadWithHttpInfo(
    String squadId,
    String idempotencyKey,
  ) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/squads/{squadId}/leave'.replaceAll('{squadId}', squadId);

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

  /// Leave a squad.
  ///
  /// Parameters:
  ///
  /// * [String] squadId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Ok?> leaveSquad(
    String squadId,
    String idempotencyKey,
  ) async {
    final response = await leaveSquadWithHttpInfo(
      squadId,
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
        'Ok',
      ) as Ok;
    }
    return null;
  }

  /// Mark this squad chat read up to now (when the chat is opened).
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] squadId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> markSquadReadWithHttpInfo(
    String squadId,
    String idempotencyKey,
  ) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/squads/{squadId}/read'.replaceAll('{squadId}', squadId);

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

  /// Mark this squad chat read up to now (when the chat is opened).
  ///
  /// Parameters:
  ///
  /// * [String] squadId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Ok?> markSquadRead(
    String squadId,
    String idempotencyKey,
  ) async {
    final response = await markSquadReadWithHttpInfo(
      squadId,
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
        'Ok',
      ) as Ok;
    }
    return null;
  }

  /// Wake-up nudges I have not seen.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> myNudgesWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/me/nudges';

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

  /// Wake-up nudges I have not seen.
  Future<NudgeList?> myNudges() async {
    final response = await myNudgesWithHttpInfo();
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
        'NudgeList',
      ) as NudgeList;
    }
    return null;
  }

  /// Squads I am in (up to 3), with invite codes.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> mySquadsWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/squads/mine';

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

  /// Squads I am in (up to 3), with invite codes.
  Future<SquadList?> mySquads() async {
    final response = await mySquadsWithHttpInfo();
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
        'SquadList',
      ) as SquadList;
    }
    return null;
  }

  /// Send a friendly wake-up nudge to a squad mate (once every 6 hours each).
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] squadId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [NudgeBody] nudgeBody:
  Future<Response> nudgeSquadMateWithHttpInfo(
    String squadId,
    String idempotencyKey, {
    NudgeBody? nudgeBody,
  }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/squads/{squadId}/nudge'.replaceAll('{squadId}', squadId);

    // ignore: prefer_final_locals
    Object? postBody = nudgeBody;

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

  /// Send a friendly wake-up nudge to a squad mate (once every 6 hours each).
  ///
  /// Parameters:
  ///
  /// * [String] squadId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [NudgeBody] nudgeBody:
  Future<Ok?> nudgeSquadMate(
    String squadId,
    String idempotencyKey, {
    NudgeBody? nudgeBody,
  }) async {
    final response = await nudgeSquadMateWithHttpInfo(
      squadId,
      idempotencyKey,
      nudgeBody: nudgeBody,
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
        'Ok',
      ) as Ok;
    }
    return null;
  }

  /// Send a chat message. No phone numbers, links, emails or handles.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] squadId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [PostChatBody] postChatBody:
  Future<Response> postSquadMessageWithHttpInfo(
    String squadId,
    String idempotencyKey, {
    PostChatBody? postChatBody,
  }) async {
    // ignore: prefer_const_declarations
    final path =
        r'/v1/squads/{squadId}/messages'.replaceAll('{squadId}', squadId);

    // ignore: prefer_final_locals
    Object? postBody = postChatBody;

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

  /// Send a chat message. No phone numbers, links, emails or handles.
  ///
  /// Parameters:
  ///
  /// * [String] squadId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [PostChatBody] postChatBody:
  Future<ChatMessageView?> postSquadMessage(
    String squadId,
    String idempotencyKey, {
    PostChatBody? postChatBody,
  }) async {
    final response = await postSquadMessageWithHttpInfo(
      squadId,
      idempotencyKey,
      postChatBody: postChatBody,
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
        'ChatMessageView',
      ) as ChatMessageView;
    }
    return null;
  }

  /// Study hours or Points this week or month, for my exam, district, a squad of mine, or everyone. Opted-in people only.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] board:
  ///
  /// * [String] period:
  ///
  /// * [String] scope:
  ///
  /// * [String] squadId:
  Future<Response> rankingsWithHttpInfo({
    String? board,
    String? period,
    String? scope,
    String? squadId,
  }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/rankings';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (board != null) {
      queryParams.addAll(_queryParams('', 'board', board));
    }
    if (period != null) {
      queryParams.addAll(_queryParams('', 'period', period));
    }
    if (scope != null) {
      queryParams.addAll(_queryParams('', 'scope', scope));
    }
    if (squadId != null) {
      queryParams.addAll(_queryParams('', 'squadId', squadId));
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

  /// Study hours or Points this week or month, for my exam, district, a squad of mine, or everyone. Opted-in people only.
  ///
  /// Parameters:
  ///
  /// * [String] board:
  ///
  /// * [String] period:
  ///
  /// * [String] scope:
  ///
  /// * [String] squadId:
  Future<Rankings?> rankings({
    String? board,
    String? period,
    String? scope,
    String? squadId,
  }) async {
    final response = await rankingsWithHttpInfo(
      board: board,
      period: period,
      scope: scope,
      squadId: squadId,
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
        'Rankings',
      ) as Rankings;
    }
    return null;
  }

  /// Report a message to the moderators.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] messageId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ReportChatBody] reportChatBody:
  Future<Response> reportSquadMessageWithHttpInfo(
    String messageId,
    String idempotencyKey, {
    ReportChatBody? reportChatBody,
  }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/squads/messages/{messageId}/report'
        .replaceAll('{messageId}', messageId);

    // ignore: prefer_final_locals
    Object? postBody = reportChatBody;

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

  /// Report a message to the moderators.
  ///
  /// Parameters:
  ///
  /// * [String] messageId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ReportChatBody] reportChatBody:
  Future<Ok?> reportSquadMessage(
    String messageId,
    String idempotencyKey, {
    ReportChatBody? reportChatBody,
  }) async {
    final response = await reportSquadMessageWithHttpInfo(
      messageId,
      idempotencyKey,
      reportChatBody: reportChatBody,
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
        'Ok',
      ) as Ok;
    }
    return null;
  }

  /// Mark my nudges as seen.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> seenNudgesWithHttpInfo(
    String idempotencyKey,
  ) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/me/nudges/seen';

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

  /// Mark my nudges as seen.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  Future<Ok?> seenNudges(
    String idempotencyKey,
  ) async {
    final response = await seenNudgesWithHttpInfo(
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
        'Ok',
      ) as Ok;
    }
    return null;
  }

  /// Show or hide when I am studying and my weekly hours in this squad.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] squadId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ShowStudyingBody] showStudyingBody:
  Future<Response> setSquadPrivacyWithHttpInfo(
    String squadId,
    String idempotencyKey, {
    ShowStudyingBody? showStudyingBody,
  }) async {
    // ignore: prefer_const_declarations
    final path =
        r'/v1/squads/{squadId}/privacy'.replaceAll('{squadId}', squadId);

    // ignore: prefer_final_locals
    Object? postBody = showStudyingBody;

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

  /// Show or hide when I am studying and my weekly hours in this squad.
  ///
  /// Parameters:
  ///
  /// * [String] squadId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ShowStudyingBody] showStudyingBody:
  Future<Ok?> setSquadPrivacy(
    String squadId,
    String idempotencyKey, {
    ShowStudyingBody? showStudyingBody,
  }) async {
    final response = await setSquadPrivacyWithHttpInfo(
      squadId,
      idempotencyKey,
      showStudyingBody: showStudyingBody,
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
        'Ok',
      ) as Ok;
    }
    return null;
  }

  /// My squad chats: last message and unread count each, newest first. Polled about once a minute.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> squadChatsWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/squads/chats';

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

  /// My squad chats: last message and unread count each, newest first. Polled about once a minute.
  Future<ChatInbox?> squadChats() async {
    final response = await squadChatsWithHttpInfo();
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
        'ChatInbox',
      ) as ChatInbox;
    }
    return null;
  }

  /// A squad I am in: members, who is studying now, and weekly hours of members who share them.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] squadId (required):
  Future<Response> squadDetailWithHttpInfo(
    String squadId,
  ) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/squads/{squadId}'.replaceAll('{squadId}', squadId);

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

  /// A squad I am in: members, who is studying now, and weekly hours of members who share them.
  ///
  /// Parameters:
  ///
  /// * [String] squadId (required):
  Future<SquadDetail?> squadDetail(
    String squadId,
  ) async {
    final response = await squadDetailWithHttpInfo(
      squadId,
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
        'SquadDetail',
      ) as SquadDetail;
    }
    return null;
  }

  /// Chat messages, newest 50, or those after a time (polling). Moderated messages come back hidden.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] squadId (required):
  ///
  /// * [DateTime] after:
  ///
  /// * [DateTime] before:
  Future<Response> squadMessagesWithHttpInfo(
    String squadId, {
    DateTime? after,
    DateTime? before,
  }) async {
    // ignore: prefer_const_declarations
    final path =
        r'/v1/squads/{squadId}/messages'.replaceAll('{squadId}', squadId);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (after != null) {
      queryParams.addAll(_queryParams('', 'after', after));
    }
    if (before != null) {
      queryParams.addAll(_queryParams('', 'before', before));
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

  /// Chat messages, newest 50, or those after a time (polling). Moderated messages come back hidden.
  ///
  /// Parameters:
  ///
  /// * [String] squadId (required):
  ///
  /// * [DateTime] after:
  ///
  /// * [DateTime] before:
  Future<ChatPage?> squadMessages(
    String squadId, {
    DateTime? after,
    DateTime? before,
  }) async {
    final response = await squadMessagesWithHttpInfo(
      squadId,
      after: after,
      before: before,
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
        'ChatPage',
      ) as ChatPage;
    }
    return null;
  }

  /// This week: squads of my main exam ranked by the study hours members chose to share.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> squadRankingWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/squads/ranking';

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

  /// This week: squads of my main exam ranked by the study hours members chose to share.
  Future<SquadRanking?> squadRanking() async {
    final response = await squadRankingWithHttpInfo();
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
        'SquadRanking',
      ) as SquadRanking;
    }
    return null;
  }
}
