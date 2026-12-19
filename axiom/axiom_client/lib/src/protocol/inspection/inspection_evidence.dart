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

abstract class InspectionEvidence
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  InspectionEvidence._({
    required this.evidenceId,
    required this.kind,
    required this.summary,
    required this.createdAt,
    this.sourceId,
    this.captureId,
    this.componentId,
    this.limitations,
    required this.isSample,
  });

  factory InspectionEvidence({
    required String evidenceId,
    required String kind,
    required String summary,
    required DateTime createdAt,
    String? sourceId,
    String? captureId,
    String? componentId,
    String? limitations,
    required bool isSample,
  }) = _InspectionEvidenceImpl;

  factory InspectionEvidence.fromJson(Map<String, dynamic> jsonSerialization) {
    return InspectionEvidence(
      evidenceId: jsonSerialization['evidenceId'] as String,
      kind: jsonSerialization['kind'] as String,
      summary: jsonSerialization['summary'] as String,
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      sourceId: jsonSerialization['sourceId'] as String?,
      captureId: jsonSerialization['captureId'] as String?,
      componentId: jsonSerialization['componentId'] as String?,
      limitations: jsonSerialization['limitations'] as String?,
      isSample: _isc.BoolJsonExtension.fromJson(jsonSerialization['isSample']),
    );
  }

  String evidenceId;

  String kind;

  String summary;

  DateTime createdAt;

  String? sourceId;

  String? captureId;

  String? componentId;

  String? limitations;

  bool isSample;

  /// Returns a shallow copy of this [InspectionEvidence]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  InspectionEvidence copyWith({
    String? evidenceId,
    String? kind,
    String? summary,
    DateTime? createdAt,
    String? sourceId,
    String? captureId,
    String? componentId,
    String? limitations,
    bool? isSample,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'InspectionEvidence',
      'evidenceId': evidenceId,
      'kind': kind,
      'summary': summary,
      'createdAt': createdAt.toJson(),
      if (sourceId != null) 'sourceId': sourceId,
      if (captureId != null) 'captureId': captureId,
      if (componentId != null) 'componentId': componentId,
      if (limitations != null) 'limitations': limitations,
      'isSample': isSample,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'InspectionEvidence',
      'evidenceId': evidenceId,
      'kind': kind,
      'summary': summary,
      'createdAt': createdAt.toJson(),
      if (sourceId != null) 'sourceId': sourceId,
      if (captureId != null) 'captureId': captureId,
      if (componentId != null) 'componentId': componentId,
      if (limitations != null) 'limitations': limitations,
      'isSample': isSample,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _InspectionEvidenceImpl extends InspectionEvidence {
  _InspectionEvidenceImpl({
    required String evidenceId,
    required String kind,
    required String summary,
    required DateTime createdAt,
    String? sourceId,
    String? captureId,
    String? componentId,
    String? limitations,
    required bool isSample,
  }) : super._(
         evidenceId: evidenceId,
         kind: kind,
         summary: summary,
         createdAt: createdAt,
         sourceId: sourceId,
         captureId: captureId,
         componentId: componentId,
         limitations: limitations,
         isSample: isSample,
       );

  /// Returns a shallow copy of this [InspectionEvidence]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  InspectionEvidence copyWith({
    String? evidenceId,
    String? kind,
    String? summary,
    DateTime? createdAt,
    Object? sourceId = _Undefined,
    Object? captureId = _Undefined,
    Object? componentId = _Undefined,
    Object? limitations = _Undefined,
    bool? isSample,
  }) {
    return InspectionEvidence(
      evidenceId: evidenceId ?? this.evidenceId,
      kind: kind ?? this.kind,
      summary: summary ?? this.summary,
      createdAt: createdAt ?? this.createdAt,
      sourceId: sourceId is String? ? sourceId : this.sourceId,
      captureId: captureId is String? ? captureId : this.captureId,
      componentId: componentId is String? ? componentId : this.componentId,
      limitations: limitations is String? ? limitations : this.limitations,
      isSample: isSample ?? this.isSample,
    );
  }
}
