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
import '../inspection/catalog_relation.dart' as _io4lxz13;

abstract class CatalogComponent
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CatalogComponent._({
    required this.id,
    required this.referenceId,
    required this.name,
    this.description,
    this.modelNodeName,
    this.relations,
    this.sourceIds,
  });

  factory CatalogComponent({
    required String id,
    required String referenceId,
    required String name,
    String? description,
    String? modelNodeName,
    List<_io4lxz13.CatalogRelation>? relations,
    List<String>? sourceIds,
  }) = _CatalogComponentImpl;

  factory CatalogComponent.fromJson(Map<String, dynamic> jsonSerialization) {
    return CatalogComponent(
      id: jsonSerialization['id'] as String,
      referenceId: jsonSerialization['referenceId'] as String,
      name: jsonSerialization['name'] as String,
      description: jsonSerialization['description'] as String?,
      modelNodeName: jsonSerialization['modelNodeName'] as String?,
      relations: jsonSerialization['relations'] == null
          ? null
          : _igkz5b3x.Protocol().deserialize<List<_io4lxz13.CatalogRelation>>(
              jsonSerialization['relations'],
            ),
      sourceIds: jsonSerialization['sourceIds'] == null
          ? null
          : _igkz5b3x.Protocol().deserialize<List<String>>(
              jsonSerialization['sourceIds'],
            ),
    );
  }

  String id;

  String referenceId;

  String name;

  String? description;

  String? modelNodeName;

  List<_io4lxz13.CatalogRelation>? relations;

  List<String>? sourceIds;

  /// Returns a shallow copy of this [CatalogComponent]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CatalogComponent copyWith({
    String? id,
    String? referenceId,
    String? name,
    String? description,
    String? modelNodeName,
    List<_io4lxz13.CatalogRelation>? relations =
        const _isc.$UndefinedList<_io4lxz13.CatalogRelation>(),
    List<String>? sourceIds = const _isc.$UndefinedList<String>(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CatalogComponent',
      'id': id,
      'referenceId': referenceId,
      'name': name,
      if (description != null) 'description': description,
      if (modelNodeName != null) 'modelNodeName': modelNodeName,
      if (relations != null)
        'relations': relations?.toJson(valueToJson: (v) => v.toJson()),
      if (sourceIds != null) 'sourceIds': sourceIds?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CatalogComponent',
      'id': id,
      'referenceId': referenceId,
      'name': name,
      if (description != null) 'description': description,
      if (modelNodeName != null) 'modelNodeName': modelNodeName,
      if (relations != null)
        'relations': relations?.toJson(
          valueToJson: (v) => v.toJsonForProtocol(),
        ),
      if (sourceIds != null) 'sourceIds': sourceIds?.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CatalogComponentImpl extends CatalogComponent {
  _CatalogComponentImpl({
    required String id,
    required String referenceId,
    required String name,
    String? description,
    String? modelNodeName,
    List<_io4lxz13.CatalogRelation>? relations,
    List<String>? sourceIds,
  }) : super._(
         id: id,
         referenceId: referenceId,
         name: name,
         description: description,
         modelNodeName: modelNodeName,
         relations: relations,
         sourceIds: sourceIds,
       );

  /// Returns a shallow copy of this [CatalogComponent]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CatalogComponent copyWith({
    String? id,
    String? referenceId,
    String? name,
    Object? description = _Undefined,
    Object? modelNodeName = _Undefined,
    List<_io4lxz13.CatalogRelation>? relations =
        const _isc.$UndefinedList<_io4lxz13.CatalogRelation>(),
    List<String>? sourceIds = const _isc.$UndefinedList<String>(),
  }) {
    return CatalogComponent(
      id: id ?? this.id,
      referenceId: referenceId ?? this.referenceId,
      name: name ?? this.name,
      description: description is String? ? description : this.description,
      modelNodeName: modelNodeName is String?
          ? modelNodeName
          : this.modelNodeName,
      relations: relations is _isc.UndefinedSentinel
          ? this.relations?.map((e0) => e0.copyWith()).toList()
          : relations,
      sourceIds: sourceIds is _isc.UndefinedSentinel
          ? this.sourceIds?.map((e0) => e0).toList()
          : sourceIds,
    );
  }
}
