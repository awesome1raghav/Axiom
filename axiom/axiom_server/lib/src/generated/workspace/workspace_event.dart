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
import 'package:axiom_server/src/generated/protocol.dart' as _i3t61h49;
import 'package:serverpod/serverpod.dart' as _is;
import '../workspace/package_observation.dart' as _iwbd5tn2;

/// A change in a workspace, sent to members' live streams.
abstract class WorkspaceEvent
    implements _is.SerializableModel, _is.ProtocolSerialization {
  WorkspaceEvent._({
    required this.workspaceId,
    required this.kind,
    this.observation,
  });

  factory WorkspaceEvent({
    required int workspaceId,
    required String kind,
    _iwbd5tn2.PackageObservation? observation,
  }) = _WorkspaceEventImpl;

  factory WorkspaceEvent.fromJson(Map<String, dynamic> jsonSerialization) {
    return WorkspaceEvent(
      workspaceId: jsonSerialization['workspaceId'] as int,
      kind: jsonSerialization['kind'] as String,
      observation: jsonSerialization['observation'] == null
          ? null
          : _i3t61h49.Protocol().deserialize<_iwbd5tn2.PackageObservation>(
              jsonSerialization['observation'],
            ),
    );
  }

  int workspaceId;

  /// package, revoked.
  String kind;

  _iwbd5tn2.PackageObservation? observation;

  /// Returns a shallow copy of this [WorkspaceEvent]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  WorkspaceEvent copyWith({
    int? workspaceId,
    String? kind,
    _iwbd5tn2.PackageObservation? observation =
        const _UndefinedWorkspaceEvent$observation(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'WorkspaceEvent',
      'workspaceId': workspaceId,
      'kind': kind,
      if (observation != null) 'observation': observation?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'WorkspaceEvent',
      'workspaceId': workspaceId,
      'kind': kind,
      if (observation != null) 'observation': observation?.toJsonForProtocol(),
    };
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _UndefinedWorkspaceEvent$observation extends _is.UndefinedSentinel
    implements _iwbd5tn2.PackageObservation {
  const _UndefinedWorkspaceEvent$observation();
}

class _WorkspaceEventImpl extends WorkspaceEvent {
  _WorkspaceEventImpl({
    required int workspaceId,
    required String kind,
    _iwbd5tn2.PackageObservation? observation,
  }) : super._(
         workspaceId: workspaceId,
         kind: kind,
         observation: observation,
       );

  /// Returns a shallow copy of this [WorkspaceEvent]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  WorkspaceEvent copyWith({
    int? workspaceId,
    String? kind,
    _iwbd5tn2.PackageObservation? observation =
        const _UndefinedWorkspaceEvent$observation(),
  }) {
    return WorkspaceEvent(
      workspaceId: workspaceId ?? this.workspaceId,
      kind: kind ?? this.kind,
      observation: observation is _is.UndefinedSentinel
          ? this.observation?.copyWith()
          : observation,
    );
  }
}
