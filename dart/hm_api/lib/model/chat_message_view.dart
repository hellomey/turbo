//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ChatMessageView {
  /// Returns a new [ChatMessageView] instance.
  ChatMessageView({
    required this.id,
    required this.userId,
    required this.displayName,
    required this.body,
    required this.hidden,
    required this.mine,
    required this.createdAt,
  });

  String id;

  String userId;

  String displayName;

  String? body;

  bool hidden;

  bool mine;

  DateTime createdAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChatMessageView &&
          other.id == id &&
          other.userId == userId &&
          other.displayName == displayName &&
          other.body == body &&
          other.hidden == hidden &&
          other.mine == mine &&
          other.createdAt == createdAt;

  @override
  int get hashCode =>
      // ignore: unnecessary_parenthesis
      (id.hashCode) +
      (userId.hashCode) +
      (displayName.hashCode) +
      (body == null ? 0 : body!.hashCode) +
      (hidden.hashCode) +
      (mine.hashCode) +
      (createdAt.hashCode);

  @override
  String toString() =>
      'ChatMessageView[id=$id, userId=$userId, displayName=$displayName, body=$body, hidden=$hidden, mine=$mine, createdAt=$createdAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    json[r'id'] = this.id;
    json[r'userId'] = this.userId;
    json[r'displayName'] = this.displayName;
    if (this.body != null) {
      json[r'body'] = this.body;
    } else {
      json[r'body'] = null;
    }
    json[r'hidden'] = this.hidden;
    json[r'mine'] = this.mine;
    json[r'createdAt'] = this.createdAt.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [ChatMessageView] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ChatMessageView? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key),
              'Required key "ChatMessageView[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null,
            'Required key "ChatMessageView[id]" has a null value in JSON.');
        assert(json[r'userId'] != null,
            'Required key "ChatMessageView[userId]" has a null value in JSON.');
        assert(json[r'displayName'] != null,
            'Required key "ChatMessageView[displayName]" has a null value in JSON.');
        assert(json[r'hidden'] != null,
            'Required key "ChatMessageView[hidden]" has a null value in JSON.');
        assert(json[r'mine'] != null,
            'Required key "ChatMessageView[mine]" has a null value in JSON.');
        assert(json[r'createdAt'] != null,
            'Required key "ChatMessageView[createdAt]" has a null value in JSON.');
        return true;
      }());

      return ChatMessageView(
        id: mapValueOfType<String>(json, r'id')!,
        userId: mapValueOfType<String>(json, r'userId')!,
        displayName: mapValueOfType<String>(json, r'displayName')!,
        body: mapValueOfType<String>(json, r'body'),
        hidden: mapValueOfType<bool>(json, r'hidden')!,
        mine: mapValueOfType<bool>(json, r'mine')!,
        createdAt: mapDateTime(json, r'createdAt', r'')!,
      );
    }
    return null;
  }

  static List<ChatMessageView> listFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final result = <ChatMessageView>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ChatMessageView.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ChatMessageView> mapFromJson(dynamic json) {
    final map = <String, ChatMessageView>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ChatMessageView.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ChatMessageView-objects as value to a dart map
  static Map<String, List<ChatMessageView>> mapListFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final map = <String, List<ChatMessageView>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ChatMessageView.listFromJson(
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
    'userId',
    'displayName',
    'body',
    'hidden',
    'mine',
    'createdAt',
  };
}
