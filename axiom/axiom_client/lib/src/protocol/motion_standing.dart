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

abstract class MotionStanding
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  MotionStanding._({
    required this.runId,
    required this.points,
    required this.completedAt,
  });

  factory MotionStanding({
    required int runId,
    required int points,
    required DateTime completedAt,
  }) = _MotionStandingImpl;

  factory MotionStanding.fromJson(Map<String, dynamic> jsonSerialization) {
    return MotionStanding(
      runId: jsonSerialization['runId'] as int,
      points: jsonSerialization['points'] as int,
      completedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['completedAt'],
      ),
    );
  }

  int runId;

  int points;

  DateTime completedAt;

  /// Returns a shallow copy of this [MotionStanding]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  MotionStanding copyWith({
    int? runId,
    int? points,
    DateTime? completedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MotionStanding',
      'runId': runId,
      'points': points,
      'completedAt': completedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'MotionStanding',
      'runId': runId,
      'points': points,
      'completedAt': completedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _MotionStandingImpl extends MotionStanding {
  _MotionStandingImpl({
    required int runId,
    required int points,
    required DateTime completedAt,
  }) : super._(
         runId: runId,
         points: points,
         completedAt: completedAt,
       );

  /// Returns a shallow copy of this [MotionStanding]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  MotionStanding copyWith({
    int? runId,
    int? points,
    DateTime? completedAt,
  }) {
    return MotionStanding(
      runId: runId ?? this.runId,
      points: points ?? this.points,
      completedAt: completedAt ?? this.completedAt,
    );
  }
}
