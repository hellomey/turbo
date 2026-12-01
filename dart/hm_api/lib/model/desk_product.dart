//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskProduct {
  /// Returns a new [DeskProduct] instance.
  DeskProduct({
    required this.id,
    required this.kind,
    required this.title,
    required this.description,
    required this.pricePaise,
    required this.days,
    required this.sparks,
    required this.badge,
    required this.recurring,
    required this.active,
    required this.sortOrder,
    required this.updatedBy,
    required this.updatedAt,
    required this.razorpayPlanId,
  });

  String id;

  DeskProductKindEnum kind;

  String title;

  String description;

  int pricePaise;

  int days;

  int sparks;

  String badge;

  bool recurring;

  bool active;

  int sortOrder;

  String? updatedBy;

  DateTime? updatedAt;

  String? razorpayPlanId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DeskProduct &&
          other.id == id &&
          other.kind == kind &&
          other.title == title &&
          other.description == description &&
          other.pricePaise == pricePaise &&
          other.days == days &&
          other.sparks == sparks &&
          other.badge == badge &&
          other.recurring == recurring &&
          other.active == active &&
          other.sortOrder == sortOrder &&
          other.updatedBy == updatedBy &&
          other.updatedAt == updatedAt &&
          other.razorpayPlanId == razorpayPlanId;

  @override
  int get hashCode =>
      // ignore: unnecessary_parenthesis
      (id.hashCode) +
      (kind.hashCode) +
      (title.hashCode) +
      (description.hashCode) +
      (pricePaise.hashCode) +
      (days.hashCode) +
      (sparks.hashCode) +
      (badge.hashCode) +
      (recurring.hashCode) +
      (active.hashCode) +
      (sortOrder.hashCode) +
      (updatedBy == null ? 0 : updatedBy!.hashCode) +
      (updatedAt == null ? 0 : updatedAt!.hashCode) +
      (razorpayPlanId == null ? 0 : razorpayPlanId!.hashCode);

  @override
  String toString() =>
      'DeskProduct[id=$id, kind=$kind, title=$title, description=$description, pricePaise=$pricePaise, days=$days, sparks=$sparks, badge=$badge, recurring=$recurring, active=$active, sortOrder=$sortOrder, updatedBy=$updatedBy, updatedAt=$updatedAt, razorpayPlanId=$razorpayPlanId]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    json[r'id'] = this.id;
    json[r'kind'] = this.kind;
    json[r'title'] = this.title;
    json[r'description'] = this.description;
    json[r'pricePaise'] = this.pricePaise;
    json[r'days'] = this.days;
    json[r'sparks'] = this.sparks;
    json[r'badge'] = this.badge;
    json[r'recurring'] = this.recurring;
    json[r'active'] = this.active;
    json[r'sortOrder'] = this.sortOrder;
    if (this.updatedBy != null) {
      json[r'updatedBy'] = this.updatedBy;
    } else {
      json[r'updatedBy'] = null;
    }
    if (this.updatedAt != null) {
      json[r'updatedAt'] = this.updatedAt!.toUtc().toIso8601String();
    } else {
      json[r'updatedAt'] = null;
    }
    if (this.razorpayPlanId != null) {
      json[r'razorpayPlanId'] = this.razorpayPlanId;
    } else {
      json[r'razorpayPlanId'] = null;
    }
    return json;
  }

  /// Returns a new [DeskProduct] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskProduct? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key),
              'Required key "DeskProduct[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null,
            'Required key "DeskProduct[id]" has a null value in JSON.');
        assert(json[r'kind'] != null,
            'Required key "DeskProduct[kind]" has a null value in JSON.');
        assert(json[r'title'] != null,
            'Required key "DeskProduct[title]" has a null value in JSON.');
        assert(json[r'description'] != null,
            'Required key "DeskProduct[description]" has a null value in JSON.');
        assert(json[r'pricePaise'] != null,
            'Required key "DeskProduct[pricePaise]" has a null value in JSON.');
        assert(json[r'days'] != null,
            'Required key "DeskProduct[days]" has a null value in JSON.');
        assert(json[r'sparks'] != null,
            'Required key "DeskProduct[sparks]" has a null value in JSON.');
        assert(json[r'badge'] != null,
            'Required key "DeskProduct[badge]" has a null value in JSON.');
        assert(json[r'recurring'] != null,
            'Required key "DeskProduct[recurring]" has a null value in JSON.');
        assert(json[r'active'] != null,
            'Required key "DeskProduct[active]" has a null value in JSON.');
        assert(json[r'sortOrder'] != null,
            'Required key "DeskProduct[sortOrder]" has a null value in JSON.');
        return true;
      }());

      return DeskProduct(
        id: mapValueOfType<String>(json, r'id')!,
        kind: DeskProductKindEnum.fromJson(json[r'kind'])!,
        title: mapValueOfType<String>(json, r'title')!,
        description: mapValueOfType<String>(json, r'description')!,
        pricePaise: mapValueOfType<int>(json, r'pricePaise')!,
        days: mapValueOfType<int>(json, r'days')!,
        sparks: mapValueOfType<int>(json, r'sparks')!,
        badge: mapValueOfType<String>(json, r'badge')!,
        recurring: mapValueOfType<bool>(json, r'recurring')!,
        active: mapValueOfType<bool>(json, r'active')!,
        sortOrder: mapValueOfType<int>(json, r'sortOrder')!,
        updatedBy: mapValueOfType<String>(json, r'updatedBy'),
        updatedAt: mapDateTime(json, r'updatedAt', r''),
        razorpayPlanId: mapValueOfType<String>(json, r'razorpayPlanId'),
      );
    }
    return null;
  }

  static List<DeskProduct> listFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final result = <DeskProduct>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskProduct.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskProduct> mapFromJson(dynamic json) {
    final map = <String, DeskProduct>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskProduct.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskProduct-objects as value to a dart map
  static Map<String, List<DeskProduct>> mapListFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final map = <String, List<DeskProduct>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskProduct.listFromJson(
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
    'kind',
    'title',
    'description',
    'pricePaise',
    'days',
    'sparks',
    'badge',
    'recurring',
    'active',
    'sortOrder',
    'updatedBy',
    'updatedAt',
    'razorpayPlanId',
  };
}

class DeskProductKindEnum {
  /// Instantiate a new enum with the provided [value].
  const DeskProductKindEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const pro = DeskProductKindEnum._(r'pro');
  static const examPass = DeskProductKindEnum._(r'exam_pass');
  static const sparks = DeskProductKindEnum._(r'sparks');
  static const proSub = DeskProductKindEnum._(r'pro_sub');
  static const trackAddon = DeskProductKindEnum._(r'track_addon');

  /// List of all possible values in this [enum][DeskProductKindEnum].
  static const values = <DeskProductKindEnum>[
    pro,
    examPass,
    sparks,
    proSub,
    trackAddon,
  ];

  static DeskProductKindEnum? fromJson(dynamic value) =>
      DeskProductKindEnumTypeTransformer().decode(value);

  static List<DeskProductKindEnum> listFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final result = <DeskProductKindEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskProductKindEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [DeskProductKindEnum] to String,
/// and [decode] dynamic data back to [DeskProductKindEnum].
class DeskProductKindEnumTypeTransformer {
  factory DeskProductKindEnumTypeTransformer() =>
      _instance ??= const DeskProductKindEnumTypeTransformer._();

  const DeskProductKindEnumTypeTransformer._();

  String encode(DeskProductKindEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a DeskProductKindEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  DeskProductKindEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'pro':
          return DeskProductKindEnum.pro;
        case r'exam_pass':
          return DeskProductKindEnum.examPass;
        case r'sparks':
          return DeskProductKindEnum.sparks;
        case r'pro_sub':
          return DeskProductKindEnum.proSub;
        case r'track_addon':
          return DeskProductKindEnum.trackAddon;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [DeskProductKindEnumTypeTransformer] instance.
  static DeskProductKindEnumTypeTransformer? _instance;
}
