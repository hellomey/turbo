//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class AiUsageOverviewBudgetAlerts {
  /// Returns a new [AiUsageOverviewBudgetAlerts] instance.
  AiUsageOverviewBudgetAlerts({
    required this.month,
    required this.level,
    this.reached = const [],
  });

  String month;

  AiUsageOverviewBudgetAlertsLevelEnum level;

  List<AiUsageOverviewBudgetAlertsReachedInner> reached;

  @override
  bool operator ==(Object other) => identical(this, other) || other is AiUsageOverviewBudgetAlerts &&
    other.month == month &&
    other.level == level &&
    _deepEquality.equals(other.reached, reached);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (month.hashCode) +
    (level.hashCode) +
    (reached.hashCode);

  @override
  String toString() => 'AiUsageOverviewBudgetAlerts[month=$month, level=$level, reached=$reached]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'month'] = this.month;
      json[r'level'] = this.level;
      json[r'reached'] = this.reached;
    return json;
  }

  /// Returns a new [AiUsageOverviewBudgetAlerts] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static AiUsageOverviewBudgetAlerts? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "AiUsageOverviewBudgetAlerts[$key]" is missing from JSON.');
        });
        assert(json[r'month'] != null, 'Required key "AiUsageOverviewBudgetAlerts[month]" has a null value in JSON.');
        assert(json[r'level'] != null, 'Required key "AiUsageOverviewBudgetAlerts[level]" has a null value in JSON.');
        assert(json[r'reached'] != null, 'Required key "AiUsageOverviewBudgetAlerts[reached]" has a null value in JSON.');
        return true;
      }());

      return AiUsageOverviewBudgetAlerts(
        month: mapValueOfType<String>(json, r'month')!,
        level: AiUsageOverviewBudgetAlertsLevelEnum.parse('${json[r'level']}'),
        reached: AiUsageOverviewBudgetAlertsReachedInner.listFromJson(json[r'reached']),
      );
    }
    return null;
  }

  static List<AiUsageOverviewBudgetAlerts> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AiUsageOverviewBudgetAlerts>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AiUsageOverviewBudgetAlerts.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, AiUsageOverviewBudgetAlerts> mapFromJson(dynamic json) {
    final map = <String, AiUsageOverviewBudgetAlerts>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = AiUsageOverviewBudgetAlerts.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of AiUsageOverviewBudgetAlerts-objects as value to a dart map
  static Map<String, List<AiUsageOverviewBudgetAlerts>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<AiUsageOverviewBudgetAlerts>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = AiUsageOverviewBudgetAlerts.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'month',
    'level',
    'reached',
  };
}


class AiUsageOverviewBudgetAlertsLevelEnum {
  /// Instantiate a new enum with the provided [value].
  const AiUsageOverviewBudgetAlertsLevelEnum._(this.value);

  /// The underlying value of this enum member.
  final num value;

  @override
  String toString() => value.toString();

  num toJson() => value;

  static const n0 = AiUsageOverviewBudgetAlertsLevelEnum._('0');
  static const n50 = AiUsageOverviewBudgetAlertsLevelEnum._('50');
  static const n80 = AiUsageOverviewBudgetAlertsLevelEnum._('80');
  static const n100 = AiUsageOverviewBudgetAlertsLevelEnum._('100');

  /// List of all possible values in this [enum][AiUsageOverviewBudgetAlertsLevelEnum].
  static const values = <AiUsageOverviewBudgetAlertsLevelEnum>[
    n0,
    n50,
    n80,
    n100,
  ];

  static AiUsageOverviewBudgetAlertsLevelEnum? fromJson(dynamic value) => AiUsageOverviewBudgetAlertsLevelEnumTypeTransformer().decode(value);

  static List<AiUsageOverviewBudgetAlertsLevelEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AiUsageOverviewBudgetAlertsLevelEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AiUsageOverviewBudgetAlertsLevelEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [AiUsageOverviewBudgetAlertsLevelEnum] to num,
/// and [decode] dynamic data back to [AiUsageOverviewBudgetAlertsLevelEnum].
class AiUsageOverviewBudgetAlertsLevelEnumTypeTransformer {
  factory AiUsageOverviewBudgetAlertsLevelEnumTypeTransformer() => _instance ??= const AiUsageOverviewBudgetAlertsLevelEnumTypeTransformer._();

  const AiUsageOverviewBudgetAlertsLevelEnumTypeTransformer._();

  num encode(AiUsageOverviewBudgetAlertsLevelEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a AiUsageOverviewBudgetAlertsLevelEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  AiUsageOverviewBudgetAlertsLevelEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case '0': return AiUsageOverviewBudgetAlertsLevelEnum.n0;
        case '50': return AiUsageOverviewBudgetAlertsLevelEnum.n50;
        case '80': return AiUsageOverviewBudgetAlertsLevelEnum.n80;
        case '100': return AiUsageOverviewBudgetAlertsLevelEnum.n100;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [AiUsageOverviewBudgetAlertsLevelEnumTypeTransformer] instance.
  static AiUsageOverviewBudgetAlertsLevelEnumTypeTransformer? _instance;
}


