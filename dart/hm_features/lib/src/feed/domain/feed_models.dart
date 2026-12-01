import 'package:flutter/foundation.dart';

@immutable
class PersonView {
  const PersonView({
    required this.id,
    required this.name,
    this.avatarId,
    this.avatarSeed,
    this.avatarStyle,
  });

  final String id;
  final String name;
  final int? avatarId;
  final String? avatarSeed;
  final String? avatarStyle;

  static PersonView fromJson(Map<String, dynamic> j) => PersonView(
    id: '${j['id']}',
    name: '${j['displayName'] ?? 'Learner'}',
    avatarId: (j['avatarId'] as num?)?.toInt(),
    avatarSeed: j['avatarSeed'] as String?,
    avatarStyle: j['avatarStyle'] as String?,
  );
}

@immutable
class PostView {
  const PostView({
    required this.id,
    required this.kind,
    required this.body,
    required this.author,
    required this.createdAt,
    this.likeCount = 0,
    this.commentCount = 0,
    this.repostCount = 0,
    this.likedByMe = false,
    this.savedByMe = false,
    this.repostedByMe = false,
    this.isMine = false,
    this.trackCode,
    this.repostOf,
  });

  final String id;

  /// text | doubt | question | study_log | milestone | mock_score | repost
  final String kind;
  final String body;
  final PersonView author;
  final DateTime createdAt;
  final int likeCount;
  final int commentCount;
  final int repostCount;
  final bool likedByMe;
  final bool savedByMe;
  final bool repostedByMe;
  final bool isMine;
  final String? trackCode;
  final PostView? repostOf;

  /// The post the actions act on: the original for a repost.
  PostView get target => repostOf ?? this;

  PostView copyWith({
    int? likeCount,
    bool? likedByMe,
    bool? savedByMe,
    int? commentCount,
    int? repostCount,
    bool? repostedByMe,
  }) => PostView(
    id: id,
    kind: kind,
    body: body,
    author: author,
    createdAt: createdAt,
    likeCount: likeCount ?? this.likeCount,
    commentCount: commentCount ?? this.commentCount,
    repostCount: repostCount ?? this.repostCount,
    likedByMe: likedByMe ?? this.likedByMe,
    savedByMe: savedByMe ?? this.savedByMe,
    repostedByMe: repostedByMe ?? this.repostedByMe,
    isMine: isMine,
    trackCode: trackCode,
    repostOf: repostOf,
  );

  static PostView fromJson(Map<String, dynamic> j) => PostView(
    id: '${j['id']}',
    kind: '${j['kind']}',
    body: '${j['body'] ?? ''}',
    author: PersonView.fromJson(Map<String, dynamic>.from(j['author'] as Map)),
    createdAt: DateTime.tryParse('${j['createdAt']}') ?? DateTime.now(),
    likeCount: (j['likeCount'] as num?)?.toInt() ?? 0,
    commentCount: (j['commentCount'] as num?)?.toInt() ?? 0,
    repostCount: (j['repostCount'] as num?)?.toInt() ?? 0,
    likedByMe: j['likedByMe'] == true,
    savedByMe: j['savedByMe'] == true,
    repostedByMe: j['repostedByMe'] == true,
    isMine: j['isMine'] == true,
    trackCode: j['trackCode'] as String?,
    repostOf: j['repostOf'] is Map
        ? PostView.fromJson(Map<String, dynamic>.from(j['repostOf'] as Map))
        : null,
  );
}

@immutable
class CommentView {
  const CommentView({
    required this.id,
    required this.body,
    required this.author,
    required this.createdAt,
    this.isMine = false,
  });

  final String id;
  final String body;
  final PersonView author;
  final DateTime createdAt;
  final bool isMine;

  static CommentView fromJson(Map<String, dynamic> j) => CommentView(
    id: '${j['id']}',
    body: '${j['body']}',
    author: PersonView.fromJson(Map<String, dynamic>.from(j['author'] as Map)),
    createdAt: DateTime.tryParse('${j['createdAt']}') ?? DateTime.now(),
    isMine: j['isMine'] == true,
  );
}

@immutable
class ProfileView {
  const ProfileView({
    required this.person,
    required this.followers,
    required this.following,
    required this.posts,
    required this.followedByMe,
    required this.isMe,
    required this.recentPosts,
    this.trackCode,
  });

  final PersonView person;
  final int followers;
  final int following;
  final int posts;
  final bool followedByMe;
  final bool isMe;
  final List<PostView> recentPosts;
  final String? trackCode;

  static ProfileView fromJson(Map<String, dynamic> j) => ProfileView(
    person: PersonView.fromJson(j),
    followers: (j['followers'] as num?)?.toInt() ?? 0,
    following: (j['following'] as num?)?.toInt() ?? 0,
    posts: (j['posts'] as num?)?.toInt() ?? 0,
    followedByMe: j['followedByMe'] == true,
    isMe: j['isMe'] == true,
    trackCode: j['trackCode'] as String?,
    recentPosts: [
      for (final p in (j['recentPosts'] as List? ?? const []))
        PostView.fromJson(Map<String, dynamic>.from(p as Map)),
    ],
  );
}

/// "now", "5m", "3h", "2d", or a date.
String ago(DateTime at, DateTime now) {
  final d = now.difference(at);
  if (d.inMinutes < 1) return 'now';
  if (d.inMinutes < 60) return '${d.inMinutes}m';
  if (d.inHours < 24) return '${d.inHours}h';
  if (d.inDays < 7) return '${d.inDays}d';
  return '${at.day}/${at.month}/${at.year % 100}';
}

/// A readable exam name from a track code (tnpsc-group-4 -> TNPSC Group 4).
String trackName(String? code) {
  if (code == null || code.isEmpty) return '';
  return code
      .split('-')
      .map(
        (w) => w.length <= 5 && !RegExp(r'^\d').hasMatch(w) && w != 'group'
            ? w.toUpperCase()
            : '${w[0].toUpperCase()}${w.substring(1)}',
      )
      .join(' ');
}
