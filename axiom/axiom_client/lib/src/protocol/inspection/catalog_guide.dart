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
import '../inspection/catalog_step.dart' as _i22sat8r;

abstract class CatalogGuide
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CatalogGuide._({
    required this.id,
    required this.referenceId,
    required this.title,
    required this.steps,
    this.summary,
    this.sourceIds,
    this.prerequisites,
    required this.isApproved,
    required this.isSample,
  });

  factory CatalogGuide({
    required String id,
    required String referenceId,
    required String title,
    required List<_i22sat8r.CatalogStep> steps,
    String? summary,
    List<String>? sourceIds,
    List<String>? prerequisites,
    required bool isApproved,
    required bool isSample,
  }) = _CatalogGuideImpl;

  factory CatalogGuide.fromJson(Map<String, dynamic> jsonSerialization) {
    return CatalogGuide(
      id: jsonSerialization['id'] as String,
      referenceId: jsonSerialization['referenceId'] as String,
      title: jsonSerialization['title'] as String,
      steps: _igkz5b3x.Protocol().deserialize<List<_i22sat8r.CatalogStep>>(
        jsonSerialization['steps'],
      ),
      summary: jsonSerialization['summary'] as String?,
      sourceIds: jsonSerialization['sourceIds'] == null
          ? null
          : _igkz5b3x.Protocol().deserialize<List<String>>(
              jsonSerialization['sourceIds'],
            ),
      prerequisites: jsonSerialization['prerequisites'] == null
          ? null
          : _igkz5b3x.Protocol().deserialize<List<String>>(
              jsonSerialization['prerequisites'],
            ),
      isApproved: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['isApproved'],
      ),
      isSample: _isc.BoolJsonExtension.fromJson(jsonSerialization['isSample']),
    );
  }

  String id;

  String referenceId;

  String title;

  List<_i22sat8r.CatalogStep> steps;

  String? summary;

  List<String>? sourceIds;

  List<String>? prerequisites;

  bool isApproved;

  bool isSample;

  /// Returns a shallow copy of this [CatalogGuide]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CatalogGuide copyWith({
    String? id,
    String? referenceId,
    String? title,
    List<_i22sat8r.CatalogStep>? steps,
    String? summary,
    List<String>? sourceIds = const _isc.$UndefinedList<String>(),
    List<String>? prerequisites = const _isc.$UndefinedList<String>(),
    bool? isApproved,
    bool? isSample,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CatalogGuide',
      'id': id,
      'referenceId': referenceId,
      'title': title,
      'steps': steps.toJson(valueToJson: (v) => v.toJson()),
      if (summary != null) 'summary': summary,
      if (sourceIds != null) 'sourceIds': sourceIds?.toJson(),
      if (prerequisites != null) 'prerequisites': prerequisites?.toJson(),
      'isApproved': isApproved,
      'isSample': isSample,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CatalogGuide',
      'id': id,
      'referenceId': referenceId,
      'title': title,
      'steps': steps.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      if (summary != null) 'summary': summary,
      if (sourceIds != null) 'sourceIds': sourceIds?.toJson(),
      if (prerequisites != null) 'prerequisites': prerequisites?.toJson(),
      'isApproved': isApproved,
      'isSample': isSample,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CatalogGuideImpl extends CatalogGuide {
  _CatalogGuideImpl({
    required String id,
    required String referenceId,
    required String title,
    required List<_i22sat8r.CatalogStep> steps,
    String? summary,
    List<String>? sourceIds,
    List<String>? prerequisites,
    required bool isApproved,
    required bool isSample,
  }) : super._(
         id: id,
         referenceId: referenceId,
         title: title,
         steps: steps,
         summary: summary,
         sourceIds: sourceIds,
         prerequisites: prerequisites,
         isApproved: isApproved,
         isSample: isSample,
       );

  /// Returns a shallow copy of this [CatalogGuide]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CatalogGuide copyWith({
    String? id,
    String? referenceId,
    String? title,
    List<_i22sat8r.CatalogStep>? steps,
    Object? summary = _Undefined,
    List<String>? sourceIds = const _isc.$UndefinedList<String>(),
    List<String>? prerequisites = const _isc.$UndefinedList<String>(),
    bool? isApproved,
    bool? isSample,
  }) {
    return CatalogGuide(
      id: id ?? this.id,
      referenceId: referenceId ?? this.referenceId,
      title: title ?? this.title,
      steps: steps ?? this.steps.map((e0) => e0.copyWith()).toList(),
      summary: summary is String? ? summary : this.summary,
      sourceIds: sourceIds is _isc.UndefinedSentinel
          ? this.sourceIds?.map((e0) => e0).toList()
          : sourceIds,
      prerequisites: prerequisites is _isc.UndefinedSentinel
          ? this.prerequisites?.map((e0) => e0).toList()
          : prerequisites,
      isApproved: isApproved ?? this.isApproved,
      isSample: isSample ?? this.isSample,
    );
  }
}
