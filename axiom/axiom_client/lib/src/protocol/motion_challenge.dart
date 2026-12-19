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

abstract class MotionChallenge
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  MotionChallenge._({
    required this.runId,
    required this.targets,
    required this.sampleIntervalMs,
    required this.samplesPerTarget,
  });

  factory MotionChallenge({
    required int runId,
    required List<int> targets,
    required int sampleIntervalMs,
    required int samplesPerTarget,
  }) = _MotionChallengeImpl;

  factory MotionChallenge.fromJson(Map<String, dynamic> jsonSerialization) {
    return MotionChallenge(
      runId: jsonSerialization['runId'] as int,
      targets: _igkz5b3x.Protocol().deserialize<List<int>>(
        jsonSerialization['targets'],
      ),
      sampleIntervalMs: jsonSerialization['sampleIntervalMs'] as int,
      samplesPerTarget: jsonSerialization['samplesPerTarget'] as int,
    );
  }

  int runId;

  List<int> targets;

  int sampleIntervalMs;

  int samplesPerTarget;

  /// Returns a shallow copy of this [MotionChallenge]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  MotionChallenge copyWith({
    int? runId,
    List<int>? targets,
    int? sampleIntervalMs,
    int? samplesPerTarget,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MotionChallenge',
      'runId': runId,
      'targets': targets.toJson(),
      'sampleIntervalMs': sampleIntervalMs,
      'samplesPerTarget': samplesPerTarget,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'MotionChallenge',
      'runId': runId,
      'targets': targets.toJson(),
      'sampleIntervalMs': sampleIntervalMs,
      'samplesPerTarget': samplesPerTarget,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _MotionChallengeImpl extends MotionChallenge {
  _MotionChallengeImpl({
    required int runId,
    required List<int> targets,
    required int sampleIntervalMs,
    required int samplesPerTarget,
  }) : super._(
         runId: runId,
         targets: targets,
         sampleIntervalMs: sampleIntervalMs,
         samplesPerTarget: samplesPerTarget,
       );

  /// Returns a shallow copy of this [MotionChallenge]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  MotionChallenge copyWith({
    int? runId,
    List<int>? targets,
    int? sampleIntervalMs,
    int? samplesPerTarget,
  }) {
    return MotionChallenge(
      runId: runId ?? this.runId,
      targets: targets ?? this.targets.map((e0) => e0).toList(),
      sampleIntervalMs: sampleIntervalMs ?? this.sampleIntervalMs,
      samplesPerTarget: samplesPerTarget ?? this.samplesPerTarget,
    );
  }
}
