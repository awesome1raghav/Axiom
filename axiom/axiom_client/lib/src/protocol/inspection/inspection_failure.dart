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

abstract class InspectionFailure
    implements
        _isc.SerializableException,
        _isc.SerializableModel,
        _isc.ProtocolSerialization {
  InspectionFailure._({required this.code});

  factory InspectionFailure({required String code}) = _InspectionFailureImpl;

  factory InspectionFailure.fromJson(Map<String, dynamic> jsonSerialization) {
    return InspectionFailure(code: jsonSerialization['code'] as String);
  }

  String code;

  /// Returns a shallow copy of this [InspectionFailure]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  InspectionFailure copyWith({String? code});
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'InspectionFailure',
      'code': code,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'InspectionFailure',
      'code': code,
    };
  }

  @override
  String toString() {
    return 'InspectionFailure(code: $code)';
  }
}

class _InspectionFailureImpl extends InspectionFailure {
  _InspectionFailureImpl({required String code}) : super._(code: code);

  /// Returns a shallow copy of this [InspectionFailure]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  InspectionFailure copyWith({String? code}) {
    return InspectionFailure(code: code ?? this.code);
  }
}
