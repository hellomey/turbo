//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class AppVersion {
  /// Returns a new [AppVersion] instance.
  AppVersion({
    required this.platform,
    required this.latestVersion,
    required this.minVersion,
    required this.releaseNotes,
    required this.downloadUrl,
  });

  AppVersionPlatformEnum platform;

  String latestVersion;

  String minVersion;

  String releaseNotes;

  String downloadUrl;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppVersion &&
          other.platform == platform &&
          other.latestVersion == latestVersion &&
          other.minVersion == minVersion &&
          other.releaseNotes == releaseNotes &&
          other.downloadUrl == downloadUrl;

  @override
  int get hashCode =>
      // ignore: unnecessary_parenthesis
      (platform.hashCode) +
      (latestVersion.hashCode) +
      (minVersion.hashCode) +
      (releaseNotes.hashCode) +
      (downloadUrl.hashCode);

  @override
  String toString() =>
      'AppVersion[platform=$platform, latestVersion=$latestVersion, minVersion=$minVersion, releaseNotes=$releaseNotes, downloadUrl=$downloadUrl]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    json[r'platform'] = this.platform;
    json[r'latestVersion'] = this.latestVersion;
    json[r'minVersion'] = this.minVersion;
    json[r'releaseNotes'] = this.releaseNotes;
    json[r'downloadUrl'] = this.downloadUrl;
    return json;
  }

  /// Returns a new [AppVersion] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static AppVersion? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key),
              'Required key "AppVersion[$key]" is missing from JSON.');
        });
        assert(json[r'platform'] != null,
            'Required key "AppVersion[platform]" has a null value in JSON.');
        assert(json[r'latestVersion'] != null,
            'Required key "AppVersion[latestVersion]" has a null value in JSON.');
        assert(json[r'minVersion'] != null,
            'Required key "AppVersion[minVersion]" has a null value in JSON.');
        assert(json[r'releaseNotes'] != null,
            'Required key "AppVersion[releaseNotes]" has a null value in JSON.');
        assert(json[r'downloadUrl'] != null,
            'Required key "AppVersion[downloadUrl]" has a null value in JSON.');
        return true;
      }());

      return AppVersion(
        platform: AppVersionPlatformEnum.fromJson(json[r'platform'])!,
        latestVersion: mapValueOfType<String>(json, r'latestVersion')!,
        minVersion: mapValueOfType<String>(json, r'minVersion')!,
        releaseNotes: mapValueOfType<String>(json, r'releaseNotes')!,
        downloadUrl: mapValueOfType<String>(json, r'downloadUrl')!,
      );
    }
    return null;
  }

  static List<AppVersion> listFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final result = <AppVersion>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AppVersion.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, AppVersion> mapFromJson(dynamic json) {
    final map = <String, AppVersion>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = AppVersion.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of AppVersion-objects as value to a dart map
  static Map<String, List<AppVersion>> mapListFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final map = <String, List<AppVersion>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = AppVersion.listFromJson(
          entry.value,
          growable: growable,
        );
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'platform',
    'latestVersion',
    'minVersion',
    'releaseNotes',
    'downloadUrl',
  };
}

class AppVersionPlatformEnum {
  /// Instantiate a new enum with the provided [value].
  const AppVersionPlatformEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const android = AppVersionPlatformEnum._(r'android');
  static const ios = AppVersionPlatformEnum._(r'ios');
  static const web = AppVersionPlatformEnum._(r'web');

  /// List of all possible values in this [enum][AppVersionPlatformEnum].
  static const values = <AppVersionPlatformEnum>[
    android,
    ios,
    web,
  ];

  static AppVersionPlatformEnum? fromJson(dynamic value) =>
      AppVersionPlatformEnumTypeTransformer().decode(value);

  static List<AppVersionPlatformEnum> listFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final result = <AppVersionPlatformEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AppVersionPlatformEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [AppVersionPlatformEnum] to String,
/// and [decode] dynamic data back to [AppVersionPlatformEnum].
class AppVersionPlatformEnumTypeTransformer {
  factory AppVersionPlatformEnumTypeTransformer() =>
      _instance ??= const AppVersionPlatformEnumTypeTransformer._();

  const AppVersionPlatformEnumTypeTransformer._();

  String encode(AppVersionPlatformEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a AppVersionPlatformEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  AppVersionPlatformEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'android':
          return AppVersionPlatformEnum.android;
        case r'ios':
          return AppVersionPlatformEnum.ios;
        case r'web':
          return AppVersionPlatformEnum.web;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [AppVersionPlatformEnumTypeTransformer] instance.
  static AppVersionPlatformEnumTypeTransformer? _instance;
}
