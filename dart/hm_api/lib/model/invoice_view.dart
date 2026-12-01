//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class InvoiceView {
  /// Returns a new [InvoiceView] instance.
  InvoiceView({
    required this.id,
    required this.purchaseId,
    required this.number,
    required this.issuedAt,
    required this.title,
    required this.sac,
    required this.gstRatePct,
    required this.totalPaise,
    required this.taxablePaise,
    required this.cgstPaise,
    required this.sgstPaise,
    required this.igstPaise,
    required this.sellerName,
    required this.sellerGstin,
    required this.sellerAddress,
    required this.buyerState,
    required this.paymentRef,
    required this.creditNote,
  });

  String id;

  String purchaseId;

  String number;

  DateTime issuedAt;

  String title;

  String sac;

  int gstRatePct;

  int totalPaise;

  int taxablePaise;

  int cgstPaise;

  int sgstPaise;

  int igstPaise;

  String sellerName;

  String? sellerGstin;

  String? sellerAddress;

  String? buyerState;

  String? paymentRef;

  InvoiceViewCreditNote creditNote;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InvoiceView &&
          other.id == id &&
          other.purchaseId == purchaseId &&
          other.number == number &&
          other.issuedAt == issuedAt &&
          other.title == title &&
          other.sac == sac &&
          other.gstRatePct == gstRatePct &&
          other.totalPaise == totalPaise &&
          other.taxablePaise == taxablePaise &&
          other.cgstPaise == cgstPaise &&
          other.sgstPaise == sgstPaise &&
          other.igstPaise == igstPaise &&
          other.sellerName == sellerName &&
          other.sellerGstin == sellerGstin &&
          other.sellerAddress == sellerAddress &&
          other.buyerState == buyerState &&
          other.paymentRef == paymentRef &&
          other.creditNote == creditNote;

  @override
  int get hashCode =>
      // ignore: unnecessary_parenthesis
      (id.hashCode) +
      (purchaseId.hashCode) +
      (number.hashCode) +
      (issuedAt.hashCode) +
      (title.hashCode) +
      (sac.hashCode) +
      (gstRatePct.hashCode) +
      (totalPaise.hashCode) +
      (taxablePaise.hashCode) +
      (cgstPaise.hashCode) +
      (sgstPaise.hashCode) +
      (igstPaise.hashCode) +
      (sellerName.hashCode) +
      (sellerGstin == null ? 0 : sellerGstin!.hashCode) +
      (sellerAddress == null ? 0 : sellerAddress!.hashCode) +
      (buyerState == null ? 0 : buyerState!.hashCode) +
      (paymentRef == null ? 0 : paymentRef!.hashCode) +
      (creditNote.hashCode);

  @override
  String toString() =>
      'InvoiceView[id=$id, purchaseId=$purchaseId, number=$number, issuedAt=$issuedAt, title=$title, sac=$sac, gstRatePct=$gstRatePct, totalPaise=$totalPaise, taxablePaise=$taxablePaise, cgstPaise=$cgstPaise, sgstPaise=$sgstPaise, igstPaise=$igstPaise, sellerName=$sellerName, sellerGstin=$sellerGstin, sellerAddress=$sellerAddress, buyerState=$buyerState, paymentRef=$paymentRef, creditNote=$creditNote]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    json[r'id'] = this.id;
    json[r'purchaseId'] = this.purchaseId;
    json[r'number'] = this.number;
    json[r'issuedAt'] = this.issuedAt.toUtc().toIso8601String();
    json[r'title'] = this.title;
    json[r'sac'] = this.sac;
    json[r'gstRatePct'] = this.gstRatePct;
    json[r'totalPaise'] = this.totalPaise;
    json[r'taxablePaise'] = this.taxablePaise;
    json[r'cgstPaise'] = this.cgstPaise;
    json[r'sgstPaise'] = this.sgstPaise;
    json[r'igstPaise'] = this.igstPaise;
    json[r'sellerName'] = this.sellerName;
    if (this.sellerGstin != null) {
      json[r'sellerGstin'] = this.sellerGstin;
    } else {
      json[r'sellerGstin'] = null;
    }
    if (this.sellerAddress != null) {
      json[r'sellerAddress'] = this.sellerAddress;
    } else {
      json[r'sellerAddress'] = null;
    }
    if (this.buyerState != null) {
      json[r'buyerState'] = this.buyerState;
    } else {
      json[r'buyerState'] = null;
    }
    if (this.paymentRef != null) {
      json[r'paymentRef'] = this.paymentRef;
    } else {
      json[r'paymentRef'] = null;
    }
    json[r'creditNote'] = this.creditNote;
    return json;
  }

  /// Returns a new [InvoiceView] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static InvoiceView? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key),
              'Required key "InvoiceView[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null,
            'Required key "InvoiceView[id]" has a null value in JSON.');
        assert(json[r'purchaseId'] != null,
            'Required key "InvoiceView[purchaseId]" has a null value in JSON.');
        assert(json[r'number'] != null,
            'Required key "InvoiceView[number]" has a null value in JSON.');
        assert(json[r'issuedAt'] != null,
            'Required key "InvoiceView[issuedAt]" has a null value in JSON.');
        assert(json[r'title'] != null,
            'Required key "InvoiceView[title]" has a null value in JSON.');
        assert(json[r'sac'] != null,
            'Required key "InvoiceView[sac]" has a null value in JSON.');
        assert(json[r'gstRatePct'] != null,
            'Required key "InvoiceView[gstRatePct]" has a null value in JSON.');
        assert(json[r'totalPaise'] != null,
            'Required key "InvoiceView[totalPaise]" has a null value in JSON.');
        assert(json[r'taxablePaise'] != null,
            'Required key "InvoiceView[taxablePaise]" has a null value in JSON.');
        assert(json[r'cgstPaise'] != null,
            'Required key "InvoiceView[cgstPaise]" has a null value in JSON.');
        assert(json[r'sgstPaise'] != null,
            'Required key "InvoiceView[sgstPaise]" has a null value in JSON.');
        assert(json[r'igstPaise'] != null,
            'Required key "InvoiceView[igstPaise]" has a null value in JSON.');
        assert(json[r'sellerName'] != null,
            'Required key "InvoiceView[sellerName]" has a null value in JSON.');
        assert(json[r'creditNote'] != null,
            'Required key "InvoiceView[creditNote]" has a null value in JSON.');
        return true;
      }());

      return InvoiceView(
        id: mapValueOfType<String>(json, r'id')!,
        purchaseId: mapValueOfType<String>(json, r'purchaseId')!,
        number: mapValueOfType<String>(json, r'number')!,
        issuedAt: mapDateTime(json, r'issuedAt', r'')!,
        title: mapValueOfType<String>(json, r'title')!,
        sac: mapValueOfType<String>(json, r'sac')!,
        gstRatePct: mapValueOfType<int>(json, r'gstRatePct')!,
        totalPaise: mapValueOfType<int>(json, r'totalPaise')!,
        taxablePaise: mapValueOfType<int>(json, r'taxablePaise')!,
        cgstPaise: mapValueOfType<int>(json, r'cgstPaise')!,
        sgstPaise: mapValueOfType<int>(json, r'sgstPaise')!,
        igstPaise: mapValueOfType<int>(json, r'igstPaise')!,
        sellerName: mapValueOfType<String>(json, r'sellerName')!,
        sellerGstin: mapValueOfType<String>(json, r'sellerGstin'),
        sellerAddress: mapValueOfType<String>(json, r'sellerAddress'),
        buyerState: mapValueOfType<String>(json, r'buyerState'),
        paymentRef: mapValueOfType<String>(json, r'paymentRef'),
        creditNote: InvoiceViewCreditNote.fromJson(json[r'creditNote'])!,
      );
    }
    return null;
  }

  static List<InvoiceView> listFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final result = <InvoiceView>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = InvoiceView.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, InvoiceView> mapFromJson(dynamic json) {
    final map = <String, InvoiceView>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = InvoiceView.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of InvoiceView-objects as value to a dart map
  static Map<String, List<InvoiceView>> mapListFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final map = <String, List<InvoiceView>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = InvoiceView.listFromJson(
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
    'purchaseId',
    'number',
    'issuedAt',
    'title',
    'sac',
    'gstRatePct',
    'totalPaise',
    'taxablePaise',
    'cgstPaise',
    'sgstPaise',
    'igstPaise',
    'sellerName',
    'sellerGstin',
    'sellerAddress',
    'buyerState',
    'paymentRef',
    'creditNote',
  };
}
