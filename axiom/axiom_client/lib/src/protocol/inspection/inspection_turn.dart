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

abstract class InspectionTurn
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  InspectionTurn._({
    required this.turnId,
    required this.role,
    required this.text,
    required this.status,
    required this.createdAt,
    this.componentId,
    required this.evidenceIds,
    required this.isSample,
  });

  factory InspectionTurn({
    required String turnId,
    required String role,
    required String text,
    required String status,
    required DateTime createdAt,
    String? componentId,
    required List<String> evidenceIds,
    required bool isSample,
  }) = _InspectionTurnImpl;

  factory InspectionTurn.fromJson(Map<String, dynamic> jsonSerialization) {
    return InspectionTurn(
      turnId: jsonSerialization['turnId'] as String,
      role: jsonSerialization['role'] as String,
      text: jsonSerialization['text'] as String,
      status: jsonSerialization['status'] as String,
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      componentId: jsonSerialization['componentId'] as String?,
      evidenceIds: _igkz5b3x.Protocol().deserialize<List<String>>(
        jsonSerialization['evidenceIds'],
      ),
      isSample: _isc.BoolJsonExtension.fromJson(jsonSerialization['isSample']),
    );
  }

  String turnId;

  String role;

  String text;

  String status;

  DateTime createdAt;

  String? componentId;

  List<String> evidenceIds;

  bool isSample;

  /// Returns a shallow copy of this [InspectionTurn]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  InspectionTurn copyWith({
    String? turnId,
    String? role,
    String? text,
    String? status,
    DateTime? createdAt,
    String? componentId,
    List<String>? evidenceIds,
    bool? isSample,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'InspectionTurn',
      'turnId': turnId,
      'role': role,
      'text': text,
      'status': status,
      'createdAt': createdAt.toJson(),
      if (componentId != null) 'componentId': componentId,
      'evidenceIds': evidenceIds.toJson(),
      'isSample': isSample,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'InspectionTurn',
      'turnId': turnId,
      'role': role,
      'text': text,
      'status': status,
      'createdAt': createdAt.toJson(),
      if (componentId != null) 'componentId': componentId,
      'evidenceIds': evidenceIds.toJson(),
      'isSample': isSample,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _InspectionTurnImpl extends InspectionTurn {
  _InspectionTurnImpl({
    required String turnId,
    required String role,
    required String text,
    required String status,
    required DateTime createdAt,
    String? componentId,
    required List<String> evidenceIds,
    required bool isSample,
  }) : super._(
         turnId: turnId,
         role: role,
         text: text,
         status: status,
         createdAt: createdAt,
         componentId: componentId,
         evidenceIds: evidenceIds,
         isSample: isSample,
       );

  /// Returns a shallow copy of this [InspectionTurn]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  InspectionTurn copyWith({
    String? turnId,
    String? role,
    String? text,
    String? status,
    DateTime? createdAt,
    Object? componentId = _Undefined,
    List<String>? evidenceIds,
    bool? isSample,
  }) {
    return InspectionTurn(
      turnId: turnId ?? this.turnId,
      role: role ?? this.role,
      text: text ?? this.text,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      componentId: componentId is String? ? componentId : this.componentId,
      evidenceIds: evidenceIds ?? this.evidenceIds.map((e0) => e0).toList(),
      isSample: isSample ?? this.isSample,
    );
  }
}
