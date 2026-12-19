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

abstract class CatalogReference
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CatalogReference._({
    required this.id,
    required this.name,
    required this.availability,
    required this.summary,
    required this.category,
    this.manufacturer,
    this.model,
    this.revision,
    this.previewAsset,
    this.modelAsset,
    this.componentIds,
    this.sourceIds,
    this.guideIds,
    required this.isSample,
  });

  factory CatalogReference({
    required String id,
    required String name,
    required String availability,
    required String summary,
    required String category,
    String? manufacturer,
    String? model,
    String? revision,
    String? previewAsset,
    String? modelAsset,
    List<String>? componentIds,
    List<String>? sourceIds,
    List<String>? guideIds,
    required bool isSample,
  }) = _CatalogReferenceImpl;

  factory CatalogReference.fromJson(Map<String, dynamic> jsonSerialization) {
    return CatalogReference(
      id: jsonSerialization['id'] as String,
      name: jsonSerialization['name'] as String,
      availability: jsonSerialization['availability'] as String,
      summary: jsonSerialization['summary'] as String,
      category: jsonSerialization['category'] as String,
      manufacturer: jsonSerialization['manufacturer'] as String?,
      model: jsonSerialization['model'] as String?,
      revision: jsonSerialization['revision'] as String?,
      previewAsset: jsonSerialization['previewAsset'] as String?,
      modelAsset: jsonSerialization['modelAsset'] as String?,
      componentIds: jsonSerialization['componentIds'] == null
          ? null
          : _igkz5b3x.Protocol().deserialize<List<String>>(
              jsonSerialization['componentIds'],
            ),
      sourceIds: jsonSerialization['sourceIds'] == null
          ? null
          : _igkz5b3x.Protocol().deserialize<List<String>>(
              jsonSerialization['sourceIds'],
            ),
      guideIds: jsonSerialization['guideIds'] == null
          ? null
          : _igkz5b3x.Protocol().deserialize<List<String>>(
              jsonSerialization['guideIds'],
            ),
      isSample: _isc.BoolJsonExtension.fromJson(jsonSerialization['isSample']),
    );
  }

  String id;

  String name;

  String availability;

  String summary;

  String category;

  String? manufacturer;

  String? model;

  String? revision;

  String? previewAsset;

  String? modelAsset;

  List<String>? componentIds;

  List<String>? sourceIds;

  List<String>? guideIds;

  bool isSample;

  /// Returns a shallow copy of this [CatalogReference]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CatalogReference copyWith({
    String? id,
    String? name,
    String? availability,
    String? summary,
    String? category,
    String? manufacturer,
    String? model,
    String? revision,
    String? previewAsset,
    String? modelAsset,
    List<String>? componentIds = const _isc.$UndefinedList<String>(),
    List<String>? sourceIds = const _isc.$UndefinedList<String>(),
    List<String>? guideIds = const _isc.$UndefinedList<String>(),
    bool? isSample,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CatalogReference',
      'id': id,
      'name': name,
      'availability': availability,
      'summary': summary,
      'category': category,
      if (manufacturer != null) 'manufacturer': manufacturer,
      if (model != null) 'model': model,
      if (revision != null) 'revision': revision,
      if (previewAsset != null) 'previewAsset': previewAsset,
      if (modelAsset != null) 'modelAsset': modelAsset,
      if (componentIds != null) 'componentIds': componentIds?.toJson(),
      if (sourceIds != null) 'sourceIds': sourceIds?.toJson(),
      if (guideIds != null) 'guideIds': guideIds?.toJson(),
      'isSample': isSample,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CatalogReference',
      'id': id,
      'name': name,
      'availability': availability,
      'summary': summary,
      'category': category,
      if (manufacturer != null) 'manufacturer': manufacturer,
      if (model != null) 'model': model,
      if (revision != null) 'revision': revision,
      if (previewAsset != null) 'previewAsset': previewAsset,
      if (modelAsset != null) 'modelAsset': modelAsset,
      if (componentIds != null) 'componentIds': componentIds?.toJson(),
      if (sourceIds != null) 'sourceIds': sourceIds?.toJson(),
      if (guideIds != null) 'guideIds': guideIds?.toJson(),
      'isSample': isSample,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CatalogReferenceImpl extends CatalogReference {
  _CatalogReferenceImpl({
    required String id,
    required String name,
    required String availability,
    required String summary,
    required String category,
    String? manufacturer,
    String? model,
    String? revision,
    String? previewAsset,
    String? modelAsset,
    List<String>? componentIds,
    List<String>? sourceIds,
    List<String>? guideIds,
    required bool isSample,
  }) : super._(
         id: id,
         name: name,
         availability: availability,
         summary: summary,
         category: category,
         manufacturer: manufacturer,
         model: model,
         revision: revision,
         previewAsset: previewAsset,
         modelAsset: modelAsset,
         componentIds: componentIds,
         sourceIds: sourceIds,
         guideIds: guideIds,
         isSample: isSample,
       );

  /// Returns a shallow copy of this [CatalogReference]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CatalogReference copyWith({
    String? id,
    String? name,
    String? availability,
    String? summary,
    String? category,
    Object? manufacturer = _Undefined,
    Object? model = _Undefined,
    Object? revision = _Undefined,
    Object? previewAsset = _Undefined,
    Object? modelAsset = _Undefined,
    List<String>? componentIds = const _isc.$UndefinedList<String>(),
    List<String>? sourceIds = const _isc.$UndefinedList<String>(),
    List<String>? guideIds = const _isc.$UndefinedList<String>(),
    bool? isSample,
  }) {
    return CatalogReference(
      id: id ?? this.id,
      name: name ?? this.name,
      availability: availability ?? this.availability,
      summary: summary ?? this.summary,
      category: category ?? this.category,
      manufacturer: manufacturer is String? ? manufacturer : this.manufacturer,
      model: model is String? ? model : this.model,
      revision: revision is String? ? revision : this.revision,
      previewAsset: previewAsset is String? ? previewAsset : this.previewAsset,
      modelAsset: modelAsset is String? ? modelAsset : this.modelAsset,
      componentIds: componentIds is _isc.UndefinedSentinel
          ? this.componentIds?.map((e0) => e0).toList()
          : componentIds,
      sourceIds: sourceIds is _isc.UndefinedSentinel
          ? this.sourceIds?.map((e0) => e0).toList()
          : sourceIds,
      guideIds: guideIds is _isc.UndefinedSentinel
          ? this.guideIds?.map((e0) => e0).toList()
          : guideIds,
      isSample: isSample ?? this.isSample,
    );
  }
}
