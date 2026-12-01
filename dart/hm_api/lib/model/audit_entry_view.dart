//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class AuditEntryView {
  /// Returns a new [AuditEntryView] instance.
  AuditEntryView({
    required this.id,
    required this.at,
    required this.actorId,
    required this.actorEmail,
    required this.actorRole,
    required this.action,
    required this.target,
    this.before,
    this.after,
  });

  String id;

  DateTime at;

  String? actorId;

  String? actorEmail;

  String actorRole;

  String action;

  String? target;

  Object? before;

  Object? after;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuditEntryView &&
          other.id == id &&
          other.at == at &&
          other.actorId == actorId &&
          other.actorEmail == actorEmail &&
          other.actorRole == actorRole &&
          other.action == action &&
          other.target == target &&
          other.before == before &&
          other.after == after;

  @override
  int get hashCode =>
      // ignore: unnecessary_parenthesis
      (id.hashCode) +
      (at.hashCode) +
      (actorId == null ? 0 : actorId!.hashCode) +
      (actorEmail == null ? 0 : actorEmail!.hashCode) +
      (actorRole.hashCode) +
      (action.hashCode) +
      (target == null ? 0 : target!.hashCode) +
      (before == null ? 0 : before!.hashCode) +
      (after == null ? 0 : after!.hashCode);

  @override
  String toString() =>
      'AuditEntryView[id=$id, at=$at, actorId=$actorId, actorEmail=$actorEmail, actorRole=$actorRole, action=$action, target=$target, before=$before, after=$after]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    json[r'id'] = this.id;
    json[r'at'] = this.at.toUtc().toIso8601String();
    if (this.actorId != null) {
      json[r'actorId'] = this.actorId;
    } else {
      json[r'actorId'] = null;
    }
    if (this.actorEmail != null) {
      json[r'actorEmail'] = this.actorEmail;
    } else {
      json[r'actorEmail'] = null;
    }
    json[r'actorRole'] = this.actorRole;
    json[r'action'] = this.action;
    if (this.target != null) {
      json[r'target'] = this.target;
    } else {
      json[r'target'] = null;
    }
    if (this.before != null) {
      json[r'before'] = this.before;
    } else {
      json[r'before'] = null;
    }
    if (this.after != null) {
      json[r'after'] = this.after;
    } else {
      json[r'after'] = null;
    }
    return json;
  }

  /// Returns a new [AuditEntryView] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static AuditEntryView? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key),
              'Required key "AuditEntryView[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null,
            'Required key "AuditEntryView[id]" has a null value in JSON.');
        assert(json[r'at'] != null,
            'Required key "AuditEntryView[at]" has a null value in JSON.');
        assert(json[r'actorRole'] != null,
            'Required key "AuditEntryView[actorRole]" has a null value in JSON.');
        assert(json[r'action'] != null,
            'Required key "AuditEntryView[action]" has a null value in JSON.');
        return true;
      }());

      return AuditEntryView(
        id: mapValueOfType<String>(json, r'id')!,
        at: mapDateTime(json, r'at', r'')!,
        actorId: mapValueOfType<String>(json, r'actorId'),
        actorEmail: mapValueOfType<String>(json, r'actorEmail'),
        actorRole: mapValueOfType<String>(json, r'actorRole')!,
        action: mapValueOfType<String>(json, r'action')!,
        target: mapValueOfType<String>(json, r'target'),
        before: mapValueOfType<Object>(json, r'before'),
        after: mapValueOfType<Object>(json, r'after'),
      );
    }
    return null;
  }

  static List<AuditEntryView> listFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final result = <AuditEntryView>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AuditEntryView.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, AuditEntryView> mapFromJson(dynamic json) {
    final map = <String, AuditEntryView>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = AuditEntryView.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of AuditEntryView-objects as value to a dart map
  static Map<String, List<AuditEntryView>> mapListFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final map = <String, List<AuditEntryView>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = AuditEntryView.listFromJson(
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
    'at',
    'actorId',
    'actorEmail',
    'actorRole',
    'action',
    'target',
  };
}
