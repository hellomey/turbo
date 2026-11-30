//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class CreateOrderBody {
  /// Returns a new [CreateOrderBody] instance.
  CreateOrderBody({
    required this.productId,
  });

  CreateOrderBodyProductIdEnum productId;

  @override
  bool operator ==(Object other) => identical(this, other) || other is CreateOrderBody &&
    other.productId == productId;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (productId.hashCode);

  @override
  String toString() => 'CreateOrderBody[productId=$productId]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'productId'] = this.productId;
    return json;
  }

  /// Returns a new [CreateOrderBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static CreateOrderBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "CreateOrderBody[$key]" is missing from JSON.');
        });
        assert(json[r'productId'] != null, 'Required key "CreateOrderBody[productId]" has a null value in JSON.');
        return true;
      }());

      return CreateOrderBody(
        productId: CreateOrderBodyProductIdEnum.fromJson(json[r'productId'])!,
      );
    }
    return null;
  }

  static List<CreateOrderBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CreateOrderBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CreateOrderBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, CreateOrderBody> mapFromJson(dynamic json) {
    final map = <String, CreateOrderBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = CreateOrderBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of CreateOrderBody-objects as value to a dart map
  static Map<String, List<CreateOrderBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<CreateOrderBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = CreateOrderBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'productId',
  };
}


class CreateOrderBodyProductIdEnum {
  /// Instantiate a new enum with the provided [value].
  const CreateOrderBodyProductIdEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const pro1m = CreateOrderBodyProductIdEnum._(r'pro_1m');
  static const pro3m = CreateOrderBodyProductIdEnum._(r'pro_3m');
  static const pro12m = CreateOrderBodyProductIdEnum._(r'pro_12m');
  static const examPass = CreateOrderBodyProductIdEnum._(r'exam_pass');
  static const sparks100 = CreateOrderBodyProductIdEnum._(r'sparks_100');
  static const sparks300 = CreateOrderBodyProductIdEnum._(r'sparks_300');
  static const sparks800 = CreateOrderBodyProductIdEnum._(r'sparks_800');

  /// List of all possible values in this [enum][CreateOrderBodyProductIdEnum].
  static const values = <CreateOrderBodyProductIdEnum>[
    pro1m,
    pro3m,
    pro12m,
    examPass,
    sparks100,
    sparks300,
    sparks800,
  ];

  static CreateOrderBodyProductIdEnum? fromJson(dynamic value) => CreateOrderBodyProductIdEnumTypeTransformer().decode(value);

  static List<CreateOrderBodyProductIdEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CreateOrderBodyProductIdEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CreateOrderBodyProductIdEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [CreateOrderBodyProductIdEnum] to String,
/// and [decode] dynamic data back to [CreateOrderBodyProductIdEnum].
class CreateOrderBodyProductIdEnumTypeTransformer {
  factory CreateOrderBodyProductIdEnumTypeTransformer() => _instance ??= const CreateOrderBodyProductIdEnumTypeTransformer._();

  const CreateOrderBodyProductIdEnumTypeTransformer._();

  String encode(CreateOrderBodyProductIdEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a CreateOrderBodyProductIdEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  CreateOrderBodyProductIdEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'pro_1m': return CreateOrderBodyProductIdEnum.pro1m;
        case r'pro_3m': return CreateOrderBodyProductIdEnum.pro3m;
        case r'pro_12m': return CreateOrderBodyProductIdEnum.pro12m;
        case r'exam_pass': return CreateOrderBodyProductIdEnum.examPass;
        case r'sparks_100': return CreateOrderBodyProductIdEnum.sparks100;
        case r'sparks_300': return CreateOrderBodyProductIdEnum.sparks300;
        case r'sparks_800': return CreateOrderBodyProductIdEnum.sparks800;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [CreateOrderBodyProductIdEnumTypeTransformer] instance.
  static CreateOrderBodyProductIdEnumTypeTransformer? _instance;
}


