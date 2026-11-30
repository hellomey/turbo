//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class FeedApi {
  FeedApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Performs an HTTP 'POST /v1/posts/{postId}/comments' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [String] postId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [CommentBody] commentBody:
  Future<Response> addCommentWithHttpInfo(String postId, String idempotencyKey, { CommentBody? commentBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/posts/{postId}/comments'
      .replaceAll('{postId}', postId);

    // ignore: prefer_final_locals
    Object? postBody = commentBody;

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

  /// Parameters:
  ///
  /// * [String] postId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [CommentBody] commentBody:
  Future<PostComment?> addComment(String postId, String idempotencyKey, { CommentBody? commentBody, }) async {
    final response = await addCommentWithHttpInfo(postId, idempotencyKey,  commentBody: commentBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'PostComment',) as PostComment;
    
    }
    return null;
  }

  /// Write a post, a doubt or a question. No phone numbers, emails or off-app handles.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [CreatePostBody] createPostBody:
  Future<Response> createPostWithHttpInfo(String idempotencyKey, { CreatePostBody? createPostBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/posts';

    // ignore: prefer_final_locals
    Object? postBody = createPostBody;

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

  /// Write a post, a doubt or a question. No phone numbers, emails or off-app handles.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [CreatePostBody] createPostBody:
  Future<FeedPost?> createPost(String idempotencyKey, { CreatePostBody? createPostBody, }) async {
    final response = await createPostWithHttpInfo(idempotencyKey,  createPostBody: createPostBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'FeedPost',) as FeedPost;
    
    }
    return null;
  }

  /// Performs an HTTP 'DELETE /v1/comments/{commentId}' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [String] commentId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> deleteCommentWithHttpInfo(String commentId, String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/comments/{commentId}'
      .replaceAll('{commentId}', commentId);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'DELETE',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Parameters:
  ///
  /// * [String] commentId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Deleted?> deleteComment(String commentId, String idempotencyKey,) async {
    final response = await deleteCommentWithHttpInfo(commentId, idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'Deleted',) as Deleted;
    
    }
    return null;
  }

  /// Performs an HTTP 'DELETE /v1/posts/{postId}' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [String] postId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> deletePostWithHttpInfo(String postId, String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/posts/{postId}'
      .replaceAll('{postId}', postId);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'DELETE',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Parameters:
  ///
  /// * [String] postId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Deleted?> deletePost(String postId, String idempotencyKey,) async {
    final response = await deletePostWithHttpInfo(postId, idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'Deleted',) as Deleted;
    
    }
    return null;
  }

  /// Performs an HTTP 'POST /v1/people/{userId}/follow' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [String] userId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ToggleBody] toggleBody:
  Future<Response> followPersonWithHttpInfo(String userId, String idempotencyKey, { ToggleBody? toggleBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/people/{userId}/follow'
      .replaceAll('{userId}', userId);

    // ignore: prefer_final_locals
    Object? postBody = toggleBody;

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

  /// Parameters:
  ///
  /// * [String] userId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ToggleBody] toggleBody:
  Future<PublicProfile?> followPerson(String userId, String idempotencyKey, { ToggleBody? toggleBody, }) async {
    final response = await followPersonWithHttpInfo(userId, idempotencyKey,  toggleBody: toggleBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'PublicProfile',) as PublicProfile;
    
    }
    return null;
  }

  /// For you (my exam track) or Mates (people I follow and me), newest first.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> getFeedWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/feed';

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

  /// For you (my exam track) or Mates (people I follow and me), newest first.
  Future<FeedPage?> getFeed() async {
    final response = await getFeedWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'FeedPage',) as FeedPage;
    
    }
    return null;
  }

  /// Performs an HTTP 'GET /v1/posts/{postId}' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [String] postId (required):
  Future<Response> getPostWithHttpInfo(String postId,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/posts/{postId}'
      .replaceAll('{postId}', postId);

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
  /// * [String] postId (required):
  Future<FeedPost?> getPost(String postId,) async {
    final response = await getPostWithHttpInfo(postId,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'FeedPost',) as FeedPost;
    
    }
    return null;
  }

  /// A learner's public profile: display name, avatar, exam, counts and recent posts.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] userId (required):
  Future<Response> getPublicProfileWithHttpInfo(String userId,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/people/{userId}'
      .replaceAll('{userId}', userId);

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

  /// A learner's public profile: display name, avatar, exam, counts and recent posts.
  ///
  /// Parameters:
  ///
  /// * [String] userId (required):
  Future<PublicProfile?> getPublicProfile(String userId,) async {
    final response = await getPublicProfileWithHttpInfo(userId,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'PublicProfile',) as PublicProfile;
    
    }
    return null;
  }

  /// Hide a post or comment a moderator found. Files a moderation case decided as hide, so learners stop seeing it and the author sees the guideline reason. Audited. Role MODERATOR or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskFeedHideBody] deskFeedHideBody:
  Future<Response> hideDeskFeedItemWithHttpInfo(String idempotencyKey, { DeskFeedHideBody? deskFeedHideBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/feed/hide';

    // ignore: prefer_final_locals
    Object? postBody = deskFeedHideBody;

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

  /// Hide a post or comment a moderator found. Files a moderation case decided as hide, so learners stop seeing it and the author sees the guideline reason. Audited. Role MODERATOR or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskFeedHideBody] deskFeedHideBody:
  Future<DeskFeedHidden?> hideDeskFeedItem(String idempotencyKey, { DeskFeedHideBody? deskFeedHideBody, }) async {
    final response = await hideDeskFeedItemWithHttpInfo(idempotencyKey,  deskFeedHideBody: deskFeedHideBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskFeedHidden',) as DeskFeedHidden;
    
    }
    return null;
  }

  /// Performs an HTTP 'POST /v1/posts/{postId}/like' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [String] postId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ToggleBody] toggleBody:
  Future<Response> likePostWithHttpInfo(String postId, String idempotencyKey, { ToggleBody? toggleBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/posts/{postId}/like'
      .replaceAll('{postId}', postId);

    // ignore: prefer_final_locals
    Object? postBody = toggleBody;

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

  /// Parameters:
  ///
  /// * [String] postId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ToggleBody] toggleBody:
  Future<FeedPost?> likePost(String postId, String idempotencyKey, { ToggleBody? toggleBody, }) async {
    final response = await likePostWithHttpInfo(postId, idempotencyKey,  toggleBody: toggleBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'FeedPost',) as FeedPost;
    
    }
    return null;
  }

  /// Performs an HTTP 'GET /v1/posts/{postId}/comments' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [String] postId (required):
  Future<Response> listCommentsWithHttpInfo(String postId,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/posts/{postId}/comments'
      .replaceAll('{postId}', postId);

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
  /// * [String] postId (required):
  Future<CommentPage?> listComments(String postId,) async {
    final response = await listCommentsWithHttpInfo(postId,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'CommentPage',) as CommentPage;
    
    }
    return null;
  }

  /// Desk Feed (plan v2 Phase 4): newest learner posts, read-only, display names only, with whether a moderator hid each. Role MODERATOR or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] cursor:
  ///
  /// * [int] limit:
  Future<Response> listDeskFeedWithHttpInfo({ String? cursor, int? limit, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/feed';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (cursor != null) {
      queryParams.addAll(_queryParams('', 'cursor', cursor));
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

  /// Desk Feed (plan v2 Phase 4): newest learner posts, read-only, display names only, with whether a moderator hid each. Role MODERATOR or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [String] cursor:
  ///
  /// * [int] limit:
  Future<DeskFeedPage?> listDeskFeed({ String? cursor, int? limit, }) async {
    final response = await listDeskFeedWithHttpInfo( cursor: cursor, limit: limit, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskFeedPage',) as DeskFeedPage;
    
    }
    return null;
  }

  /// Performs an HTTP 'GET /v1/me/saved-posts' operation and returns the [Response].
  Future<Response> mySavedPostsWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/me/saved-posts';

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

  Future<FeedPage?> mySavedPosts() async {
    final response = await mySavedPostsWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'FeedPage',) as FeedPage;
    
    }
    return null;
  }

  /// Report a post or comment to Desk Moderation.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ReportPostBody] reportPostBody:
  Future<Response> reportPostWithHttpInfo(String idempotencyKey, { ReportPostBody? reportPostBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/posts/report';

    // ignore: prefer_final_locals
    Object? postBody = reportPostBody;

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

  /// Report a post or comment to Desk Moderation.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ReportPostBody] reportPostBody:
  Future<ReportedResult?> reportPost(String idempotencyKey, { ReportPostBody? reportPostBody, }) async {
    final response = await reportPostWithHttpInfo(idempotencyKey,  reportPostBody: reportPostBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ReportedResult',) as ReportedResult;
    
    }
    return null;
  }

  /// Performs an HTTP 'POST /v1/posts/{postId}/repost' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [String] postId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> repostWithHttpInfo(String postId, String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/posts/{postId}/repost'
      .replaceAll('{postId}', postId);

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

  /// Parameters:
  ///
  /// * [String] postId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<FeedPost?> repost(String postId, String idempotencyKey,) async {
    final response = await repostWithHttpInfo(postId, idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'FeedPost',) as FeedPost;
    
    }
    return null;
  }

  /// Performs an HTTP 'POST /v1/posts/{postId}/save' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [String] postId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ToggleBody] toggleBody:
  Future<Response> savePostWithHttpInfo(String postId, String idempotencyKey, { ToggleBody? toggleBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/posts/{postId}/save'
      .replaceAll('{postId}', postId);

    // ignore: prefer_final_locals
    Object? postBody = toggleBody;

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

  /// Parameters:
  ///
  /// * [String] postId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ToggleBody] toggleBody:
  Future<FeedPost?> savePost(String postId, String idempotencyKey, { ToggleBody? toggleBody, }) async {
    final response = await savePostWithHttpInfo(postId, idempotencyKey,  toggleBody: toggleBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'FeedPost',) as FeedPost;
    
    }
    return null;
  }

  /// Find learners by display name.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> searchWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/search';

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

  /// Find learners by display name.
  Future<SearchResult?> search() async {
    final response = await searchWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SearchResult',) as SearchResult;
    
    }
    return null;
  }

  /// Share a real study moment (a session, a lamp, a mock score) after the learner taps Share.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SharePostBody] sharePostBody:
  Future<Response> sharePostWithHttpInfo(String idempotencyKey, { SharePostBody? sharePostBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/posts/share';

    // ignore: prefer_final_locals
    Object? postBody = sharePostBody;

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

  /// Share a real study moment (a session, a lamp, a mock score) after the learner taps Share.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SharePostBody] sharePostBody:
  Future<FeedPost?> sharePost(String idempotencyKey, { SharePostBody? sharePostBody, }) async {
    final response = await sharePostWithHttpInfo(idempotencyKey,  sharePostBody: sharePostBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'FeedPost',) as FeedPost;
    
    }
    return null;
  }
}
