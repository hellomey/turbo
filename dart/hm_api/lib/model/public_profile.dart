//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class PublicProfile {
  /// Returns a new [PublicProfile] instance.
  PublicProfile({
    required this.id,
    required this.displayName,
    required this.avatarId,
    this.avatarSeed,
    this.avatarStyle,
    required this.trackCode,
    required this.followers,
    required this.following,
    required this.posts,
    required this.followedByMe,
    required this.isMe,
    this.recentPosts = const [],
  });

  String id;

  String displayName;

  int? avatarId;

  String? avatarSeed;

  String? avatarStyle;

  String? trackCode;

  int followers;

  int following;

  int posts;

  bool followedByMe;

  bool isMe;

  List<FeedPost> recentPosts;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PublicProfile &&
          other.id == id &&
          other.displayName == displayName &&
          other.avatarId == avatarId &&
          other.avatarSeed == avatarSeed &&
          other.avatarStyle == avatarStyle &&
          other.trackCode == trackCode &&
          other.followers == followers &&
          other.following == following &&
          other.posts == posts &&
          other.followedByMe == followedByMe &&
          other.isMe == isMe &&
          _deepEquality.equals(other.recentPosts, recentPosts);

  @override
  int get hashCode =>
      // ignore: unnecessary_parenthesis
      (id.hashCode) +
      (displayName.hashCode) +
      (avatarId == null ? 0 : avatarId!.hashCode) +
      (avatarSeed == null ? 0 : avatarSeed!.hashCode) +
      (avatarStyle == null ? 0 : avatarStyle!.hashCode) +
      (trackCode == null ? 0 : trackCode!.hashCode) +
      (followers.hashCode) +
      (following.hashCode) +
      (posts.hashCode) +
      (followedByMe.hashCode) +
      (isMe.hashCode) +
      (recentPosts.hashCode);

  @override
  String toString() =>
      'PublicProfile[id=$id, displayName=$displayName, avatarId=$avatarId, avatarSeed=$avatarSeed, avatarStyle=$avatarStyle, trackCode=$trackCode, followers=$followers, following=$following, posts=$posts, followedByMe=$followedByMe, isMe=$isMe, recentPosts=$recentPosts]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    json[r'id'] = this.id;
    json[r'displayName'] = this.displayName;
    if (this.avatarId != null) {
      json[r'avatarId'] = this.avatarId;
    } else {
      json[r'avatarId'] = null;
    }
    if (this.avatarSeed != null) {
      json[r'avatarSeed'] = this.avatarSeed;
    } else {
      json[r'avatarSeed'] = null;
    }
    if (this.avatarStyle != null) {
      json[r'avatarStyle'] = this.avatarStyle;
    } else {
      json[r'avatarStyle'] = null;
    }
    if (this.trackCode != null) {
      json[r'trackCode'] = this.trackCode;
    } else {
      json[r'trackCode'] = null;
    }
    json[r'followers'] = this.followers;
    json[r'following'] = this.following;
    json[r'posts'] = this.posts;
    json[r'followedByMe'] = this.followedByMe;
    json[r'isMe'] = this.isMe;
    json[r'recentPosts'] = this.recentPosts;
    return json;
  }

  /// Returns a new [PublicProfile] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PublicProfile? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key),
              'Required key "PublicProfile[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null,
            'Required key "PublicProfile[id]" has a null value in JSON.');
        assert(json[r'displayName'] != null,
            'Required key "PublicProfile[displayName]" has a null value in JSON.');
        assert(json[r'followers'] != null,
            'Required key "PublicProfile[followers]" has a null value in JSON.');
        assert(json[r'following'] != null,
            'Required key "PublicProfile[following]" has a null value in JSON.');
        assert(json[r'posts'] != null,
            'Required key "PublicProfile[posts]" has a null value in JSON.');
        assert(json[r'followedByMe'] != null,
            'Required key "PublicProfile[followedByMe]" has a null value in JSON.');
        assert(json[r'isMe'] != null,
            'Required key "PublicProfile[isMe]" has a null value in JSON.');
        assert(json[r'recentPosts'] != null,
            'Required key "PublicProfile[recentPosts]" has a null value in JSON.');
        return true;
      }());

      return PublicProfile(
        id: mapValueOfType<String>(json, r'id')!,
        displayName: mapValueOfType<String>(json, r'displayName')!,
        avatarId: mapValueOfType<int>(json, r'avatarId'),
        avatarSeed: mapValueOfType<String>(json, r'avatarSeed'),
        avatarStyle: mapValueOfType<String>(json, r'avatarStyle'),
        trackCode: mapValueOfType<String>(json, r'trackCode'),
        followers: mapValueOfType<int>(json, r'followers')!,
        following: mapValueOfType<int>(json, r'following')!,
        posts: mapValueOfType<int>(json, r'posts')!,
        followedByMe: mapValueOfType<bool>(json, r'followedByMe')!,
        isMe: mapValueOfType<bool>(json, r'isMe')!,
        recentPosts: FeedPost.listFromJson(json[r'recentPosts']),
      );
    }
    return null;
  }

  static List<PublicProfile> listFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final result = <PublicProfile>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PublicProfile.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PublicProfile> mapFromJson(dynamic json) {
    final map = <String, PublicProfile>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PublicProfile.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PublicProfile-objects as value to a dart map
  static Map<String, List<PublicProfile>> mapListFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final map = <String, List<PublicProfile>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PublicProfile.listFromJson(
          entry.value,
          growable: growable,
        );
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'displayName',
    'avatarId',
    'trackCode',
    'followers',
    'following',
    'posts',
    'followedByMe',
    'isMe',
    'recentPosts',
  };
}
