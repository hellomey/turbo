//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DirectMessageView {
  /// Returns a new [DirectMessageView] instance.
  DirectMessageView({
    required this.id,
    required this.mine,
    required this.body,
    required this.hidden,
    required this.createdAt,
    required this.expiresAt,
  });

  String id;

  bool mine;

  String? body;

  bool hidden;

  DateTime createdAt;

  DateTime? expiresAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DirectMessageView &&
    other.id == id &&
    other.mine == mine &&
    other.body == body &&
    other.hidden == hidden &&
    other.createdAt == createdAt &&
    other.expiresAt == expiresAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (mine.hashCode) +
    (body == null ? 0 : body!.hashCode) +
    (hidden.hashCode) +
    (createdAt.hashCode) +
    (expiresAt == null ? 0 : expiresAt!.hashCode);

  @override
  String toString() => 'DirectMessageView[id=$id, mine=$mine, body=$body, hidden=$hidden, createdAt=$createdAt, expiresAt=$expiresAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'mine'] = this.mine;
    if (this.body != null) {
      json[r'body'] = this.body;
    } else {
      json[r'body'] = null;
    }
      json[r'hidden'] = this.hidden;
      json[r'createdAt'] = this.createdAt.toUtc().toIso8601String();
    if (this.expiresAt != null) {
      json[r'expiresAt'] = this.expiresAt!.toUtc().toIso8601String();
    } else {
      json[r'expiresAt'] = null;
    }
    return json;
  }

  /// Returns a new [DirectMessageView] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DirectMessageView? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DirectMessageView[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "DirectMessageView[id]" has a null value in JSON.');
        assert(json[r'mine'] != null, 'Required key "DirectMessageView[mine]" has a null value in JSON.');
        assert(json[r'hidden'] != null, 'Required key "DirectMessageView[hidden]" has a null value in JSON.');
        assert(json[r'createdAt'] != null, 'Required key "DirectMessageView[createdAt]" has a null value in JSON.');
        return true;
      }());

      return DirectMessageView(
        id: mapValueOfType<String>(json, r'id')!,
        mine: mapValueOfType<bool>(json, r'mine')!,
        body: mapValueOfType<String>(json, r'body'),
        hidden: mapValueOfType<bool>(json, r'hidden')!,
        createdAt: mapDateTime(json, r'createdAt', r'')!,
        expiresAt: mapDateTime(json, r'expiresAt', r''),
      );
    }
    return null;
  }

  static List<DirectMessageView> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DirectMessageView>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DirectMessageView.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DirectMessageView> mapFromJson(dynamic json) {
    final map = <String, DirectMessageView>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DirectMessageView.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DirectMessageView-objects as value to a dart map
  static Map<String, List<DirectMessageView>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DirectMessageView>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DirectMessageView.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'mine',
    'body',
    'hidden',
    'createdAt',
    'expiresAt',
  };
}

