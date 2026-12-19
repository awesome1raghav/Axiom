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
import 'package:axiom_client/src/protocol/protocol.dart' as _igkz5b3x;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import '../inspection/inspection_capture.dart' as _iqfbeud0;
import '../inspection/inspection_evidence.dart' as _ijh9k8t4;
import '../inspection/inspection_match.dart' as _ix9vallh;
import '../inspection/inspection_measurement.dart' as _iga1p0od;
import '../inspection/inspection_turn.dart' as _iovbeo9f;

abstract class InspectionContent
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  InspectionContent._({
    required this.title,
    this.referenceId,
    required this.revisionStatus,
    this.match,
    required this.captures,
    this.selectedComponentId,
    required this.conversation,
    required this.evidence,
    required this.measurements,
    this.activeGuideId,
    this.guideStepIndex,
    required this.isReferenceOnly,
    required this.isSample,
  });

  factory InspectionContent({
    required String title,
    String? referenceId,
    required String revisionStatus,
    _ix9vallh.InspectionMatch? match,
    required List<_iqfbeud0.InspectionCapture> captures,
    String? selectedComponentId,
    required List<_iovbeo9f.InspectionTurn> conversation,
    required List<_ijh9k8t4.InspectionEvidence> evidence,
    required List<_iga1p0od.InspectionMeasurement> measurements,
    String? activeGuideId,
    int? guideStepIndex,
    required bool isReferenceOnly,
    required bool isSample,
  }) = _InspectionContentImpl;

  factory InspectionContent.fromJson(Map<String, dynamic> jsonSerialization) {
    return InspectionContent(
      title: jsonSerialization['title'] as String,
      referenceId: jsonSerialization['referenceId'] as String?,
      revisionStatus: jsonSerialization['revisionStatus'] as String,
      match: jsonSerialization['match'] == null
          ? null
          : _igkz5b3x.Protocol().deserialize<_ix9vallh.InspectionMatch>(
              jsonSerialization['match'],
            ),
      captures: _igkz5b3x.Protocol()
          .deserialize<List<_iqfbeud0.InspectionCapture>>(
            jsonSerialization['captures'],
          ),
      selectedComponentId: jsonSerialization['selectedComponentId'] as String?,
      conversation: _igkz5b3x.Protocol()
          .deserialize<List<_iovbeo9f.InspectionTurn>>(
            jsonSerialization['conversation'],
          ),
      evidence: _igkz5b3x.Protocol()
          .deserialize<List<_ijh9k8t4.InspectionEvidence>>(
            jsonSerialization['evidence'],
          ),
      measurements: _igkz5b3x.Protocol()
          .deserialize<List<_iga1p0od.InspectionMeasurement>>(
            jsonSerialization['measurements'],
          ),
      activeGuideId: jsonSerialization['activeGuideId'] as String?,
      guideStepIndex: jsonSerialization['guideStepIndex'] as int?,
      isReferenceOnly: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['isReferenceOnly'],
      ),
      isSample: _isc.BoolJsonExtension.fromJson(jsonSerialization['isSample']),
    );
  }

  String title;

  String? referenceId;

  String revisionStatus;

  _ix9vallh.InspectionMatch? match;

  List<_iqfbeud0.InspectionCapture> captures;

  String? selectedComponentId;

  List<_iovbeo9f.InspectionTurn> conversation;

  List<_ijh9k8t4.InspectionEvidence> evidence;

  List<_iga1p0od.InspectionMeasurement> measurements;

  String? activeGuideId;

  int? guideStepIndex;

  bool isReferenceOnly;

  bool isSample;

  /// Returns a shallow copy of this [InspectionContent]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  InspectionContent copyWith({
    String? title,
    String? referenceId,
    String? revisionStatus,
    _ix9vallh.InspectionMatch? match =
        const _UndefinedInspectionContent$match(),
    List<_iqfbeud0.InspectionCapture>? captures,
    String? selectedComponentId,
    List<_iovbeo9f.InspectionTurn>? conversation,
    List<_ijh9k8t4.InspectionEvidence>? evidence,
    List<_iga1p0od.InspectionMeasurement>? measurements,
    String? activeGuideId,
    int? guideStepIndex,
    bool? isReferenceOnly,
    bool? isSample,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'InspectionContent',
      'title': title,
      if (referenceId != null) 'referenceId': referenceId,
      'revisionStatus': revisionStatus,
      if (match != null) 'match': match?.toJson(),
      'captures': captures.toJson(valueToJson: (v) => v.toJson()),
      if (selectedComponentId != null)
        'selectedComponentId': selectedComponentId,
      'conversation': conversation.toJson(valueToJson: (v) => v.toJson()),
      'evidence': evidence.toJson(valueToJson: (v) => v.toJson()),
      'measurements': measurements.toJson(valueToJson: (v) => v.toJson()),
      if (activeGuideId != null) 'activeGuideId': activeGuideId,
      if (guideStepIndex != null) 'guideStepIndex': guideStepIndex,
      'isReferenceOnly': isReferenceOnly,
      'isSample': isSample,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'InspectionContent',
      'title': title,
      if (referenceId != null) 'referenceId': referenceId,
      'revisionStatus': revisionStatus,
      if (match != null) 'match': match?.toJsonForProtocol(),
      'captures': captures.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      if (selectedComponentId != null)
        'selectedComponentId': selectedComponentId,
      'conversation': conversation.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'evidence': evidence.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'measurements': measurements.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      if (activeGuideId != null) 'activeGuideId': activeGuideId,
      if (guideStepIndex != null) 'guideStepIndex': guideStepIndex,
      'isReferenceOnly': isReferenceOnly,
      'isSample': isSample,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedInspectionContent$match extends _isc.UndefinedSentinel
    implements _ix9vallh.InspectionMatch {
  const _UndefinedInspectionContent$match();
}

class _InspectionContentImpl extends InspectionContent {
  _InspectionContentImpl({
    required String title,
    String? referenceId,
    required String revisionStatus,
    _ix9vallh.InspectionMatch? match,
    required List<_iqfbeud0.InspectionCapture> captures,
    String? selectedComponentId,
    required List<_iovbeo9f.InspectionTurn> conversation,
    required List<_ijh9k8t4.InspectionEvidence> evidence,
    required List<_iga1p0od.InspectionMeasurement> measurements,
    String? activeGuideId,
    int? guideStepIndex,
    required bool isReferenceOnly,
    required bool isSample,
  }) : super._(
         title: title,
         referenceId: referenceId,
         revisionStatus: revisionStatus,
         match: match,
         captures: captures,
         selectedComponentId: selectedComponentId,
         conversation: conversation,
         evidence: evidence,
         measurements: measurements,
         activeGuideId: activeGuideId,
         guideStepIndex: guideStepIndex,
         isReferenceOnly: isReferenceOnly,
         isSample: isSample,
       );

  /// Returns a shallow copy of this [InspectionContent]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  InspectionContent copyWith({
    String? title,
    Object? referenceId = _Undefined,
    String? revisionStatus,
    _ix9vallh.InspectionMatch? match =
        const _UndefinedInspectionContent$match(),
    List<_iqfbeud0.InspectionCapture>? captures,
    Object? selectedComponentId = _Undefined,
    List<_iovbeo9f.InspectionTurn>? conversation,
    List<_ijh9k8t4.InspectionEvidence>? evidence,
    List<_iga1p0od.InspectionMeasurement>? measurements,
    Object? activeGuideId = _Undefined,
    Object? guideStepIndex = _Undefined,
    bool? isReferenceOnly,
    bool? isSample,
  }) {
    return InspectionContent(
      title: title ?? this.title,
      referenceId: referenceId is String? ? referenceId : this.referenceId,
      revisionStatus: revisionStatus ?? this.revisionStatus,
      match: match is _isc.UndefinedSentinel ? this.match?.copyWith() : match,
      captures: captures ?? this.captures.map((e0) => e0.copyWith()).toList(),
      selectedComponentId: selectedComponentId is String?
          ? selectedComponentId
          : this.selectedComponentId,
      conversation:
          conversation ?? this.conversation.map((e0) => e0.copyWith()).toList(),
      evidence: evidence ?? this.evidence.map((e0) => e0.copyWith()).toList(),
      measurements:
          measurements ?? this.measurements.map((e0) => e0.copyWith()).toList(),
      activeGuideId: activeGuideId is String?
          ? activeGuideId
          : this.activeGuideId,
      guideStepIndex: guideStepIndex is int?
          ? guideStepIndex
          : this.guideStepIndex,
      isReferenceOnly: isReferenceOnly ?? this.isReferenceOnly,
      isSample: isSample ?? this.isSample,
    );
  }
}
