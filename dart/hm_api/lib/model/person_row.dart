//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class PersonRow {
  /// Returns a new [PersonRow] instance.
  PersonRow({
    required this.id,
    required this.displayName,
    required this.avatarId,
    this.avatarSeed,
    this.avatarStyle,
    required this.trackCode,
    required this.followedByMe,
    required this.isMe,
  });

  String id;

  String displayName;

  int? avatarId;

  String? avatarSeed;

  String? avatarStyle;

  String? trackCode;

  bool followedByMe;

  bool isMe;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PersonRow &&
    other.id == id &&
    other.displayName == displayName &&
    other.avatarId == avatarId &&
    other.avatarSeed == avatarSeed &&
    other.avatarStyle == avatarStyle &&
    other.trackCode == trackCode &&
    other.followedByMe == followedByMe &&
    other.isMe == isMe;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (displayName.hashCode) +
    (avatarId == null ? 0 : avatarId!.hashCode) +
    (avatarSeed == null ? 0 : avatarSeed!.hashCode) +
    (avatarStyle == null ? 0 : avatarStyle!.hashCode) +
    (trackCode == null ? 0 : trackCode!.hashCode) +
    (followedByMe.hashCode) +
    (isMe.hashCode);

  @override
  String toString() => 'PersonRow[id=$id, displayName=$displayName, avatarId=$avatarId, avatarSeed=$avatarSeed, avatarStyle=$avatarStyle, trackCode=$trackCode, followedByMe=$followedByMe, isMe=$isMe]';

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
      json[r'followedByMe'] = this.followedByMe;
      json[r'isMe'] = this.isMe;
    return json;
  }

  /// Returns a new [PersonRow] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PersonRow? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "PersonRow[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "PersonRow[id]" has a null value in JSON.');
        assert(json[r'displayName'] != null, 'Required key "PersonRow[displayName]" has a null value in JSON.');
        assert(json[r'followedByMe'] != null, 'Required key "PersonRow[followedByMe]" has a null value in JSON.');
        assert(json[r'isMe'] != null, 'Required key "PersonRow[isMe]" has a null value in JSON.');
        return true;
      }());

      return PersonRow(
        id: mapValueOfType<String>(json, r'id')!,
        displayName: mapValueOfType<String>(json, r'displayName')!,
        avatarId: mapValueOfType<int>(json, r'avatarId'),
        avatarSeed: mapValueOfType<String>(json, r'avatarSeed'),
        avatarStyle: mapValueOfType<String>(json, r'avatarStyle'),
        trackCode: mapValueOfType<String>(json, r'trackCode'),
        followedByMe: mapValueOfType<bool>(json, r'followedByMe')!,
        isMe: mapValueOfType<bool>(json, r'isMe')!,
      );
    }
    return null;
  }

  static List<PersonRow> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PersonRow>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PersonRow.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PersonRow> mapFromJson(dynamic json) {
    final map = <String, PersonRow>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PersonRow.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PersonRow-objects as value to a dart map
  static Map<String, List<PersonRow>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PersonRow>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PersonRow.listFromJson(entry.value, growable: growable,);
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
    'followedByMe',
    'isMe',
  };
}

