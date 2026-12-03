//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class MockCoverageRow {
  /// Returns a new [MockCoverageRow] instance.
  MockCoverageRow({
    required this.examCode,
    required this.examName,
    required this.paperName,
    this.sections = const [],
    required this.fullPossible,
    required this.liveFull,
    required this.liveFree,
    required this.liveSectional,
    required this.archived,
    required this.practice,
    required this.missing,
  });

  String examCode;

  String examName;

  String? paperName;

  List<MockCoverageRowSectionsInner> sections;

  bool fullPossible;

  int liveFull;

  int liveFree;

  int liveSectional;

  int archived;

  bool practice;

  String? missing;

  @override
  bool operator ==(Object other) => identical(this, other) || other is MockCoverageRow &&
    other.examCode == examCode &&
    other.examName == examName &&
    other.paperName == paperName &&
    _deepEquality.equals(other.sections, sections) &&
    other.fullPossible == fullPossible &&
    other.liveFull == liveFull &&
    other.liveFree == liveFree &&
    other.liveSectional == liveSectional &&
    other.archived == archived &&
    other.practice == practice &&
    other.missing == missing;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (examCode.hashCode) +
    (examName.hashCode) +
    (paperName == null ? 0 : paperName!.hashCode) +
    (sections.hashCode) +
    (fullPossible.hashCode) +
    (liveFull.hashCode) +
    (liveFree.hashCode) +
    (liveSectional.hashCode) +
    (archived.hashCode) +
    (practice.hashCode) +
    (missing == null ? 0 : missing!.hashCode);

  @override
  String toString() => 'MockCoverageRow[examCode=$examCode, examName=$examName, paperName=$paperName, sections=$sections, fullPossible=$fullPossible, liveFull=$liveFull, liveFree=$liveFree, liveSectional=$liveSectional, archived=$archived, practice=$practice, missing=$missing]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'examCode'] = this.examCode;
      json[r'examName'] = this.examName;
    if (this.paperName != null) {
      json[r'paperName'] = this.paperName;
    } else {
      json[r'paperName'] = null;
    }
      json[r'sections'] = this.sections;
      json[r'fullPossible'] = this.fullPossible;
      json[r'liveFull'] = this.liveFull;
      json[r'liveFree'] = this.liveFree;
      json[r'liveSectional'] = this.liveSectional;
      json[r'archived'] = this.archived;
      json[r'practice'] = this.practice;
    if (this.missing != null) {
      json[r'missing'] = this.missing;
    } else {
      json[r'missing'] = null;
    }
    return json;
  }

  /// Returns a new [MockCoverageRow] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static MockCoverageRow? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "MockCoverageRow[$key]" is missing from JSON.');
        });
        assert(json[r'examCode'] != null, 'Required key "MockCoverageRow[examCode]" has a null value in JSON.');
        assert(json[r'examName'] != null, 'Required key "MockCoverageRow[examName]" has a null value in JSON.');
        assert(json[r'sections'] != null, 'Required key "MockCoverageRow[sections]" has a null value in JSON.');
        assert(json[r'fullPossible'] != null, 'Required key "MockCoverageRow[fullPossible]" has a null value in JSON.');
        assert(json[r'liveFull'] != null, 'Required key "MockCoverageRow[liveFull]" has a null value in JSON.');
        assert(json[r'liveFree'] != null, 'Required key "MockCoverageRow[liveFree]" has a null value in JSON.');
        assert(json[r'liveSectional'] != null, 'Required key "MockCoverageRow[liveSectional]" has a null value in JSON.');
        assert(json[r'archived'] != null, 'Required key "MockCoverageRow[archived]" has a null value in JSON.');
        assert(json[r'practice'] != null, 'Required key "MockCoverageRow[practice]" has a null value in JSON.');
        return true;
      }());

      return MockCoverageRow(
        examCode: mapValueOfType<String>(json, r'examCode')!,
        examName: mapValueOfType<String>(json, r'examName')!,
        paperName: mapValueOfType<String>(json, r'paperName'),
        sections: MockCoverageRowSectionsInner.listFromJson(json[r'sections']),
        fullPossible: mapValueOfType<bool>(json, r'fullPossible')!,
        liveFull: mapValueOfType<int>(json, r'liveFull')!,
        liveFree: mapValueOfType<int>(json, r'liveFree')!,
        liveSectional: mapValueOfType<int>(json, r'liveSectional')!,
        archived: mapValueOfType<int>(json, r'archived')!,
        practice: mapValueOfType<bool>(json, r'practice')!,
        missing: mapValueOfType<String>(json, r'missing'),
      );
    }
    return null;
  }

  static List<MockCoverageRow> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <MockCoverageRow>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = MockCoverageRow.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, MockCoverageRow> mapFromJson(dynamic json) {
    final map = <String, MockCoverageRow>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = MockCoverageRow.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of MockCoverageRow-objects as value to a dart map
  static Map<String, List<MockCoverageRow>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<MockCoverageRow>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = MockCoverageRow.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'examCode',
    'examName',
    'paperName',
    'sections',
    'fullPossible',
    'liveFull',
    'liveFree',
    'liveSectional',
    'archived',
    'practice',
    'missing',
  };
}

