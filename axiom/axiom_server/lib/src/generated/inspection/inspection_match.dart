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
import 'package:axiom_server/src/generated/protocol.dart' as _i3t61h49;
import 'package:serverpod/serverpod.dart' as _is;

abstract class InspectionMatch
    implements _is.SerializableModel, _is.ProtocolSerialization {
  InspectionMatch._({
    required this.referenceId,
    required this.basis,
    this.confidence,
    required this.observedEvidenceIds,
    required this.revisionStatus,
    this.limitations,
  });

  factory InspectionMatch({
    required String referenceId,
    required String basis,
    double? confidence,
    required List<String> observedEvidenceIds,
    required String revisionStatus,
    String? limitations,
  }) = _InspectionMatchImpl;

  factory InspectionMatch.fromJson(Map<String, dynamic> jsonSerialization) {
    return InspectionMatch(
      referenceId: jsonSerialization['referenceId'] as String,
      basis: jsonSerialization['basis'] as String,
      confidence: (jsonSerialization['confidence'] as num?)?.toDouble(),
      observedEvidenceIds: _i3t61h49.Protocol().deserialize<List<String>>(
        jsonSerialization['observedEvidenceIds'],
      ),
      revisionStatus: jsonSerialization['revisionStatus'] as String,
      limitations: jsonSerialization['limitations'] as String?,
    );
  }

  String referenceId;

  String basis;

  double? confidence;

  List<String> observedEvidenceIds;

  String revisionStatus;

  String? limitations;

  /// Returns a shallow copy of this [InspectionMatch]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  InspectionMatch copyWith({
    String? referenceId,
    String? basis,
    double? confidence,
    List<String>? observedEvidenceIds,
    String? revisionStatus,
    String? limitations,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'InspectionMatch',
      'referenceId': referenceId,
      'basis': basis,
      if (confidence != null) 'confidence': confidence,
      'observedEvidenceIds': observedEvidenceIds.toJson(),
      'revisionStatus': revisionStatus,
      if (limitations != null) 'limitations': limitations,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'InspectionMatch',
      'referenceId': referenceId,
      'basis': basis,
      if (confidence != null) 'confidence': confidence,
      'observedEvidenceIds': observedEvidenceIds.toJson(),
      'revisionStatus': revisionStatus,
      if (limitations != null) 'limitations': limitations,
    };
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _InspectionMatchImpl extends InspectionMatch {
  _InspectionMatchImpl({
    required String referenceId,
    required String basis,
    double? confidence,
    required List<String> observedEvidenceIds,
    required String revisionStatus,
    String? limitations,
  }) : super._(
         referenceId: referenceId,
         basis: basis,
         confidence: confidence,
         observedEvidenceIds: observedEvidenceIds,
         revisionStatus: revisionStatus,
         limitations: limitations,
       );

  /// Returns a shallow copy of this [InspectionMatch]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  InspectionMatch copyWith({
    String? referenceId,
    String? basis,
    Object? confidence = _Undefined,
    List<String>? observedEvidenceIds,
    String? revisionStatus,
    Object? limitations = _Undefined,
  }) {
    return InspectionMatch(
      referenceId: referenceId ?? this.referenceId,
      basis: basis ?? this.basis,
      confidence: confidence is double? ? confidence : this.confidence,
      observedEvidenceIds:
          observedEvidenceIds ??
          this.observedEvidenceIds.map((e0) => e0).toList(),
      revisionStatus: revisionStatus ?? this.revisionStatus,
      limitations: limitations is String? ? limitations : this.limitations,
    );
  }
}
