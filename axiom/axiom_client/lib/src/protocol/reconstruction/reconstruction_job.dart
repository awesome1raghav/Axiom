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

/// Private local photo-to-3D approximation. Never a verified reference model.
abstract class ReconstructionJob
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ReconstructionJob._({
    this.id,
    required this.owner,
    required this.sessionKey,
    required this.requestId,
    required this.workerId,
    required this.inputDigest,
    required this.createdAt,
    required this.status,
    required this.message,
    this.modelPath,
    this.triangles,
  });

  factory ReconstructionJob({
    int? id,
    required String owner,
    required String sessionKey,
    required String requestId,
    required String workerId,
    required String inputDigest,
    required DateTime createdAt,
    required String status,
    required String message,
    String? modelPath,
    int? triangles,
  }) = _ReconstructionJobImpl;

  factory ReconstructionJob.fromJson(Map<String, dynamic> jsonSerialization) {
    return ReconstructionJob(
      id: jsonSerialization['id'] as int?,
      owner: jsonSerialization['owner'] as String,
      sessionKey: jsonSerialization['sessionKey'] as String,
      requestId: jsonSerialization['requestId'] as String,
      workerId: jsonSerialization['workerId'] as String,
      inputDigest: jsonSerialization['inputDigest'] as String,
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      status: jsonSerialization['status'] as String,
      message: jsonSerialization['message'] as String,
      modelPath: jsonSerialization['modelPath'] as String?,
      triangles: jsonSerialization['triangles'] as int?,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String owner;

  String sessionKey;

  String requestId;

  String workerId;

  String inputDigest;

  DateTime createdAt;

  String status;

  String message;

  String? modelPath;

  int? triangles;

  /// Returns a shallow copy of this [ReconstructionJob]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ReconstructionJob copyWith({
    int? id,
    String? owner,
    String? sessionKey,
    String? requestId,
    String? workerId,
    String? inputDigest,
    DateTime? createdAt,
    String? status,
    String? message,
    String? modelPath,
    int? triangles,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ReconstructionJob',
      if (id != null) 'id': id,
      'owner': owner,
      'sessionKey': sessionKey,
      'requestId': requestId,
      'workerId': workerId,
      'inputDigest': inputDigest,
      'createdAt': createdAt.toJson(),
      'status': status,
      'message': message,
      if (modelPath != null) 'modelPath': modelPath,
      if (triangles != null) 'triangles': triangles,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ReconstructionJob',
      if (id != null) 'id': id,
      'owner': owner,
      'sessionKey': sessionKey,
      'requestId': requestId,
      'workerId': workerId,
      'inputDigest': inputDigest,
      'createdAt': createdAt.toJson(),
      'status': status,
      'message': message,
      if (modelPath != null) 'modelPath': modelPath,
      if (triangles != null) 'triangles': triangles,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ReconstructionJobImpl extends ReconstructionJob {
  _ReconstructionJobImpl({
    int? id,
    required String owner,
    required String sessionKey,
    required String requestId,
    required String workerId,
    required String inputDigest,
    required DateTime createdAt,
    required String status,
    required String message,
    String? modelPath,
    int? triangles,
  }) : super._(
         id: id,
         owner: owner,
         sessionKey: sessionKey,
         requestId: requestId,
         workerId: workerId,
         inputDigest: inputDigest,
         createdAt: createdAt,
         status: status,
         message: message,
         modelPath: modelPath,
         triangles: triangles,
       );

  /// Returns a shallow copy of this [ReconstructionJob]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ReconstructionJob copyWith({
    Object? id = _Undefined,
    String? owner,
    String? sessionKey,
    String? requestId,
    String? workerId,
    String? inputDigest,
    DateTime? createdAt,
    String? status,
    String? message,
    Object? modelPath = _Undefined,
    Object? triangles = _Undefined,
  }) {
    return ReconstructionJob(
      id: id is int? ? id : this.id,
      owner: owner ?? this.owner,
      sessionKey: sessionKey ?? this.sessionKey,
      requestId: requestId ?? this.requestId,
      workerId: workerId ?? this.workerId,
      inputDigest: inputDigest ?? this.inputDigest,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
      message: message ?? this.message,
      modelPath: modelPath is String? ? modelPath : this.modelPath,
      triangles: triangles is int? ? triangles : this.triangles,
    );
  }
}
