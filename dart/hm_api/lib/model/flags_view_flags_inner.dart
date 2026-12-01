//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class FlagsViewFlagsInner {
  /// Returns a new [FlagsViewFlagsInner] instance.
  FlagsViewFlagsInner({
    required this.key,
    required this.description,
    required this.enabled,
    required this.locked,
    required this.updatedAt,
  });

  String key;

  String description;

  bool enabled;

  bool locked;

  DateTime? updatedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FlagsViewFlagsInner &&
          other.key == key &&
          other.description == description &&
          other.enabled == enabled &&
          other.locked == locked &&
          other.updatedAt == updatedAt;

  @override
  int get hashCode =>
      // ignore: unnecessary_parenthesis
      (key.hashCode) +
      (description.hashCode) +
      (enabled.hashCode) +
      (locked.hashCode) +
      (updatedAt == null ? 0 : updatedAt!.hashCode);

  @override
  String toString() =>
      'FlagsViewFlagsInner[key=$key, description=$description, enabled=$enabled, locked=$locked, updatedAt=$updatedAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    json[r'key'] = this.key;
    json[r'description'] = this.description;
    json[r'enabled'] = this.enabled;
    json[r'locked'] = this.locked;
    if (this.updatedAt != null) {
      json[r'updatedAt'] = this.updatedAt!.toUtc().toIso8601String();
    } else {
      json[r'updatedAt'] = null;
    }
    return json;
  }

  /// Returns a new [FlagsViewFlagsInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static FlagsViewFlagsInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key),
              'Required key "FlagsViewFlagsInner[$key]" is missing from JSON.');
        });
        assert(json[r'key'] != null,
            'Required key "FlagsViewFlagsInner[key]" has a null value in JSON.');
        assert(json[r'description'] != null,
            'Required key "FlagsViewFlagsInner[description]" has a null value in JSON.');
        assert(json[r'enabled'] != null,
            'Required key "FlagsViewFlagsInner[enabled]" has a null value in JSON.');
        assert(json[r'locked'] != null,
            'Required key "FlagsViewFlagsInner[locked]" has a null value in JSON.');
        return true;
      }());

      return FlagsViewFlagsInner(
        key: mapValueOfType<String>(json, r'key')!,
        description: mapValueOfType<String>(json, r'description')!,
        enabled: mapValueOfType<bool>(json, r'enabled')!,
        locked: mapValueOfType<bool>(json, r'locked')!,
        updatedAt: mapDateTime(json, r'updatedAt', r''),
      );
    }
    return null;
  }

  static List<FlagsViewFlagsInner> listFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final result = <FlagsViewFlagsInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = FlagsViewFlagsInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, FlagsViewFlagsInner> mapFromJson(dynamic json) {
    final map = <String, FlagsViewFlagsInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = FlagsViewFlagsInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of FlagsViewFlagsInner-objects as value to a dart map
  static Map<String, List<FlagsViewFlagsInner>> mapListFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final map = <String, List<FlagsViewFlagsInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = FlagsViewFlagsInner.listFromJson(
          entry.value,
          growable: growable,
        );
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'key',
    'description',
    'enabled',
    'locked',
    'updatedAt',
  };
}
