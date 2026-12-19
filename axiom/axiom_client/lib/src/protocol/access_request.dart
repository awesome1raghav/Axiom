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

abstract class AccessRequest
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  AccessRequest._({
    this.id,
    required this.email,
    required this.createdAt,
  });

  factory AccessRequest({
    int? id,
    required String email,
    required DateTime createdAt,
  }) = _AccessRequestImpl;

  factory AccessRequest.fromJson(Map<String, dynamic> jsonSerialization) {
    return AccessRequest(
      id: jsonSerialization['id'] as int?,
      email: jsonSerialization['email'] as String,
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String email;

  DateTime createdAt;

  /// Returns a shallow copy of this [AccessRequest]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  AccessRequest copyWith({
    int? id,
    String? email,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AccessRequest',
      if (id != null) 'id': id,
      'email': email,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AccessRequest',
      if (id != null) 'id': id,
      'email': email,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AccessRequestImpl extends AccessRequest {
  _AccessRequestImpl({
    int? id,
    required String email,
    required DateTime createdAt,
  }) : super._(
         id: id,
         email: email,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [AccessRequest]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  AccessRequest copyWith({
    Object? id = _Undefined,
    String? email,
    DateTime? createdAt,
  }) {
    return AccessRequest(
      id: id is int? ? id : this.id,
      email: email ?? this.email,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
