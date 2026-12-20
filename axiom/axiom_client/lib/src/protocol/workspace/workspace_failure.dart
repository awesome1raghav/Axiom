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

/// A workspace or package request the server refused.
abstract class WorkspaceFailure
    implements
        _isc.SerializableException,
        _isc.SerializableModel,
        _isc.ProtocolSerialization {
  WorkspaceFailure._({
    required this.code,
    required this.message,
  });

  factory WorkspaceFailure({
    required String code,
    required String message,
  }) = _WorkspaceFailureImpl;

  factory WorkspaceFailure.fromJson(Map<String, dynamic> jsonSerialization) {
    return WorkspaceFailure(
      code: jsonSerialization['code'] as String,
      message: jsonSerialization['message'] as String,
    );
  }

  /// invalid, not_found, forbidden, conflict, limit or storage.
  String code;

  String message;

  /// Returns a shallow copy of this [WorkspaceFailure]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  WorkspaceFailure copyWith({
    String? code,
    String? message,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'WorkspaceFailure',
      'code': code,
      'message': message,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'WorkspaceFailure',
      'code': code,
      'message': message,
    };
  }

  @override
  String toString() {
    return 'WorkspaceFailure(code: $code, message: $message)';
  }
}

class _WorkspaceFailureImpl extends WorkspaceFailure {
  _WorkspaceFailureImpl({
    required String code,
    required String message,
  }) : super._(
         code: code,
         message: message,
       );

  /// Returns a shallow copy of this [WorkspaceFailure]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  WorkspaceFailure copyWith({
    String? code,
    String? message,
  }) {
    return WorkspaceFailure(
      code: code ?? this.code,
      message: message ?? this.message,
    );
  }
}
