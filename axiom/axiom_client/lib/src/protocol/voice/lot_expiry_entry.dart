/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_client/serverpod_client.dart' as _isc;

/// One dated lot or package, in the order it expires.
abstract class LotExpiryEntry
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  LotExpiryEntry._({
    this.lotCode,
    required this.date,
    required this.precision,
    required this.kind,
    required this.source,
    required this.detail,
  });

  factory LotExpiryEntry({
    String? lotCode,
    required String date,
    required String precision,
    required String kind,
    required String source,
    required String detail,
  }) = _LotExpiryEntryImpl;

  factory LotExpiryEntry.fromJson(Map<String, dynamic> jsonSerialization) {
    return LotExpiryEntry(
      lotCode: jsonSerialization['lotCode'] as String?,
      date: jsonSerialization['date'] as String,
      precision: jsonSerialization['precision'] as String,
      kind: jsonSerialization['kind'] as String,
      source: jsonSerialization['source'] as String,
      detail: jsonSerialization['detail'] as String,
    );
  }

  /// Null when the package's batch is not known.
  String? lotCode;

  /// YYYY-MM-DD, or YYYY-MM for month precision.
  String date;

  /// day or month.
  String precision;

  /// expiry, use_by or best_before.
  String kind;

  /// registry, demo_registry or package_review.
  String source;

  String detail;

  /// Returns a shallow copy of this [LotExpiryEntry]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  LotExpiryEntry copyWith({
    String? lotCode,
    String? date,
    String? precision,
    String? kind,
    String? source,
    String? detail,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'LotExpiryEntry',
      if (lotCode != null) 'lotCode': lotCode,
      'date': date,
      'precision': precision,
      'kind': kind,
      'source': source,
      'detail': detail,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'LotExpiryEntry',
      if (lotCode != null) 'lotCode': lotCode,
      'date': date,
      'precision': precision,
      'kind': kind,
      'source': source,
      'detail': detail,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _LotExpiryEntryImpl extends LotExpiryEntry {
  _LotExpiryEntryImpl({
    String? lotCode,
    required String date,
    required String precision,
    required String kind,
    required String source,
    required String detail,
  }) : super._(
         lotCode: lotCode,
         date: date,
         precision: precision,
         kind: kind,
         source: source,
         detail: detail,
       );

  /// Returns a shallow copy of this [LotExpiryEntry]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  LotExpiryEntry copyWith({
    Object? lotCode = _Undefined,
    String? date,
    String? precision,
    String? kind,
    String? source,
    String? detail,
  }) {
    return LotExpiryEntry(
      lotCode: lotCode is String? ? lotCode : this.lotCode,
      date: date ?? this.date,
      precision: precision ?? this.precision,
      kind: kind ?? this.kind,
      source: source ?? this.source,
      detail: detail ?? this.detail,
    );
  }
}
