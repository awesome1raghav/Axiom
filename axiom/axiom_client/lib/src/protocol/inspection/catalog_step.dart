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

abstract class CatalogStep
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CatalogStep._({
    required this.id,
    required this.instruction,
    this.prerequisite,
    this.componentId,
    this.checkpoint,
    this.limitation,
  });

  factory CatalogStep({
    required String id,
    required String instruction,
    String? prerequisite,
    String? componentId,
    String? checkpoint,
    String? limitation,
  }) = _CatalogStepImpl;

  factory CatalogStep.fromJson(Map<String, dynamic> jsonSerialization) {
    return CatalogStep(
      id: jsonSerialization['id'] as String,
      instruction: jsonSerialization['instruction'] as String,
      prerequisite: jsonSerialization['prerequisite'] as String?,
      componentId: jsonSerialization['componentId'] as String?,
      checkpoint: jsonSerialization['checkpoint'] as String?,
      limitation: jsonSerialization['limitation'] as String?,
    );
  }

  String id;

  String instruction;

  String? prerequisite;

  String? componentId;

  String? checkpoint;

  String? limitation;

  /// Returns a shallow copy of this [CatalogStep]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CatalogStep copyWith({
    String? id,
    String? instruction,
    String? prerequisite,
    String? componentId,
    String? checkpoint,
    String? limitation,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CatalogStep',
      'id': id,
      'instruction': instruction,
      if (prerequisite != null) 'prerequisite': prerequisite,
      if (componentId != null) 'componentId': componentId,
      if (checkpoint != null) 'checkpoint': checkpoint,
      if (limitation != null) 'limitation': limitation,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CatalogStep',
      'id': id,
      'instruction': instruction,
      if (prerequisite != null) 'prerequisite': prerequisite,
      if (componentId != null) 'componentId': componentId,
      if (checkpoint != null) 'checkpoint': checkpoint,
      if (limitation != null) 'limitation': limitation,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CatalogStepImpl extends CatalogStep {
  _CatalogStepImpl({
    required String id,
    required String instruction,
    String? prerequisite,
    String? componentId,
    String? checkpoint,
    String? limitation,
  }) : super._(
         id: id,
         instruction: instruction,
         prerequisite: prerequisite,
         componentId: componentId,
         checkpoint: checkpoint,
         limitation: limitation,
       );

  /// Returns a shallow copy of this [CatalogStep]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CatalogStep copyWith({
    String? id,
    String? instruction,
    Object? prerequisite = _Undefined,
    Object? componentId = _Undefined,
    Object? checkpoint = _Undefined,
    Object? limitation = _Undefined,
  }) {
    return CatalogStep(
      id: id ?? this.id,
      instruction: instruction ?? this.instruction,
      prerequisite: prerequisite is String? ? prerequisite : this.prerequisite,
      componentId: componentId is String? ? componentId : this.componentId,
      checkpoint: checkpoint is String? ? checkpoint : this.checkpoint,
      limitation: limitation is String? ? limitation : this.limitation,
    );
  }
}
