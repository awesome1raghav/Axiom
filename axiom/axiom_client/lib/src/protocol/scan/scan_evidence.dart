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

/// Where one value in a scan result came from.
abstract class ScanEvidence
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ScanEvidence._({
    required this.field,
    required this.value,
    required this.source,
    required this.detail,
  });

  factory ScanEvidence({
    required String field,
    required String value,
    required String source,
    required String detail,
  }) = _ScanEvidenceImpl;

  factory ScanEvidence.fromJson(Map<String, dynamic> jsonSerialization) {
    return ScanEvidence(
      field: jsonSerialization['field'] as String,
      value: jsonSerialization['value'] as String,
      source: jsonSerialization['source'] as String,
      detail: jsonSerialization['detail'] as String,
    );
  }

  String field;

  String value;

  /// barcode, registry or demo_registry.
  String source;

  String detail;

  /// Returns a shallow copy of this [ScanEvidence]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ScanEvidence copyWith({
    String? field,
    String? value,
    String? source,
    String? detail,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ScanEvidence',
      'field': field,
      'value': value,
      'source': source,
      'detail': detail,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ScanEvidence',
      'field': field,
      'value': value,
      'source': source,
      'detail': detail,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _ScanEvidenceImpl extends ScanEvidence {
  _ScanEvidenceImpl({
    required String field,
    required String value,
    required String source,
    required String detail,
  }) : super._(
         field: field,
         value: value,
         source: source,
         detail: detail,
       );

  /// Returns a shallow copy of this [ScanEvidence]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ScanEvidence copyWith({
    String? field,
    String? value,
    String? source,
    String? detail,
  }) {
    return ScanEvidence(
      field: field ?? this.field,
      value: value ?? this.value,
      source: source ?? this.source,
      detail: detail ?? this.detail,
    );
  }
}
