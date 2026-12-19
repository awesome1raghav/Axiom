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

abstract class CatalogRelation
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CatalogRelation._({
    required this.kind,
    required this.componentId,
  });

  factory CatalogRelation({
    required String kind,
    required String componentId,
  }) = _CatalogRelationImpl;

  factory CatalogRelation.fromJson(Map<String, dynamic> jsonSerialization) {
    return CatalogRelation(
      kind: jsonSerialization['kind'] as String,
      componentId: jsonSerialization['componentId'] as String,
    );
  }

  String kind;

  String componentId;

  /// Returns a shallow copy of this [CatalogRelation]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CatalogRelation copyWith({
    String? kind,
    String? componentId,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CatalogRelation',
      'kind': kind,
      'componentId': componentId,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CatalogRelation',
      'kind': kind,
      'componentId': componentId,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _CatalogRelationImpl extends CatalogRelation {
  _CatalogRelationImpl({
    required String kind,
    required String componentId,
  }) : super._(
         kind: kind,
         componentId: componentId,
       );

  /// Returns a shallow copy of this [CatalogRelation]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CatalogRelation copyWith({
    String? kind,
    String? componentId,
  }) {
    return CatalogRelation(
      kind: kind ?? this.kind,
      componentId: componentId ?? this.componentId,
    );
  }
}
