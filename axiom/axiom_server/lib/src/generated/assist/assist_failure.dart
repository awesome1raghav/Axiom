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
import 'package:serverpod/serverpod.dart' as _is;

abstract class AssistFailure
    implements
        _is.SerializableException,
        _is.SerializableModel,
        _is.ProtocolSerialization {
  AssistFailure._({required this.code});

  factory AssistFailure({required String code}) = _AssistFailureImpl;

  factory AssistFailure.fromJson(Map<String, dynamic> jsonSerialization) {
    return AssistFailure(code: jsonSerialization['code'] as String);
  }

  String code;

  /// Returns a shallow copy of this [AssistFailure]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  AssistFailure copyWith({String? code});
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AssistFailure',
      'code': code,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AssistFailure',
      'code': code,
    };
  }

  @override
  String toString() {
    return 'AssistFailure(code: $code)';
  }
}

class _AssistFailureImpl extends AssistFailure {
  _AssistFailureImpl({required String code}) : super._(code: code);

  /// Returns a shallow copy of this [AssistFailure]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  AssistFailure copyWith({String? code}) {
    return AssistFailure(code: code ?? this.code);
  }
}
