//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class MockCoverageRowSectionsInner {
  /// Returns a new [MockCoverageRowSectionsInner] instance.
  MockCoverageRowSectionsInner({
    required this.code,
    required this.name,
    required this.needed,
    required this.available,
  });

  String code;

  String name;

  int needed;

  int available;

  @override
  bool operator ==(Object other) => identical(this, other) || other is MockCoverageRowSectionsInner &&
    other.code == code &&
    other.name == name &&
    other.needed == needed &&
    other.available == available;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (code.hashCode) +
    (name.hashCode) +
    (needed.hashCode) +
    (available.hashCode);

  @override
  String toString() => 'MockCoverageRowSectionsInner[code=$code, name=$name, needed=$needed, available=$available]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'code'] = this.code;
      json[r'name'] = this.name;
      json[r'needed'] = this.needed;
      json[r'available'] = this.available;
    return json;
  }

  /// Returns a new [MockCoverageRowSectionsInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static MockCoverageRowSectionsInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "MockCoverageRowSectionsInner[$key]" is missing from JSON.');
        });
        assert(json[r'code'] != null, 'Required key "MockCoverageRowSectionsInner[code]" has a null value in JSON.');
        assert(json[r'name'] != null, 'Required key "MockCoverageRowSectionsInner[name]" has a null value in JSON.');
        assert(json[r'needed'] != null, 'Required key "MockCoverageRowSectionsInner[needed]" has a null value in JSON.');
        assert(json[r'available'] != null, 'Required key "MockCoverageRowSectionsInner[available]" has a null value in JSON.');
        return true;
      }());

      return MockCoverageRowSectionsInner(
        code: mapValueOfType<String>(json, r'code')!,
        name: mapValueOfType<String>(json, r'name')!,
        needed: mapValueOfType<int>(json, r'needed')!,
        available: mapValueOfType<int>(json, r'available')!,
      );
    }
    return null;
  }

  static List<MockCoverageRowSectionsInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <MockCoverageRowSectionsInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = MockCoverageRowSectionsInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, MockCoverageRowSectionsInner> mapFromJson(dynamic json) {
    final map = <String, MockCoverageRowSectionsInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = MockCoverageRowSectionsInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of MockCoverageRowSectionsInner-objects as value to a dart map
  static Map<String, List<MockCoverageRowSectionsInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<MockCoverageRowSectionsInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = MockCoverageRowSectionsInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'code',
    'name',
    'needed',
    'available',
  };
}

