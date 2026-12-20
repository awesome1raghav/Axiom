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

/// A freshly created join code, shown once to the owner.
abstract class WorkspaceInviteCode
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  WorkspaceInviteCode._({
    required this.code,
    required this.expiresAt,
  });

  factory WorkspaceInviteCode({
    required String code,
    required DateTime expiresAt,
  }) = _WorkspaceInviteCodeImpl;

  factory WorkspaceInviteCode.fromJson(Map<String, dynamic> jsonSerialization) {
    return WorkspaceInviteCode(
      code: jsonSerialization['code'] as String,
      expiresAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['expiresAt'],
      ),
    );
  }

  String code;

  DateTime expiresAt;

  /// Returns a shallow copy of this [WorkspaceInviteCode]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  WorkspaceInviteCode copyWith({
    String? code,
    DateTime? expiresAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'WorkspaceInviteCode',
      'code': code,
      'expiresAt': expiresAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'WorkspaceInviteCode',
      'code': code,
      'expiresAt': expiresAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _WorkspaceInviteCodeImpl extends WorkspaceInviteCode {
  _WorkspaceInviteCodeImpl({
    required String code,
    required DateTime expiresAt,
  }) : super._(
         code: code,
         expiresAt: expiresAt,
       );

  /// Returns a shallow copy of this [WorkspaceInviteCode]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  WorkspaceInviteCode copyWith({
    String? code,
    DateTime? expiresAt,
  }) {
    return WorkspaceInviteCode(
      code: code ?? this.code,
      expiresAt: expiresAt ?? this.expiresAt,
    );
  }
}
