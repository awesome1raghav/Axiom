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

abstract class MotionRun
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  MotionRun._({
    this.id,
    required this.owner,
    required this.targets,
    required this.startedAt,
    this.completedAt,
    this.points,
  });

  factory MotionRun({
    int? id,
    required String owner,
    required List<int> targets,
    required DateTime startedAt,
    DateTime? completedAt,
    int? points,
  }) = _MotionRunImpl;

  factory MotionRun.fromJson(Map<String, dynamic> jsonSerialization) {
    return MotionRun(
      id: jsonSerialization['id'] as int?,
      owner: jsonSerialization['owner'] as String,
      targets: _igkz5b3x.Protocol().deserialize<List<int>>(
        jsonSerialization['targets'],
      ),
      startedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['startedAt'],
      ),
      completedAt: jsonSerialization['completedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['completedAt'],
            ),
      points: jsonSerialization['points'] as int?,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String owner;

  List<int> targets;

  DateTime startedAt;

  DateTime? completedAt;

  int? points;

  /// Returns a shallow copy of this [MotionRun]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  MotionRun copyWith({
    int? id,
    String? owner,
    List<int>? targets,
    DateTime? startedAt,
    DateTime? completedAt = const _isc.$UndefinedDateTime(),
    int? points,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MotionRun',
      if (id != null) 'id': id,
      'owner': owner,
      'targets': targets.toJson(),
      'startedAt': startedAt.toJson(),
      if (completedAt != null) 'completedAt': completedAt?.toJson(),
      if (points != null) 'points': points,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'MotionRun',
      if (id != null) 'id': id,
      'owner': owner,
      'targets': targets.toJson(),
      'startedAt': startedAt.toJson(),
      if (completedAt != null) 'completedAt': completedAt?.toJson(),
      if (points != null) 'points': points,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _MotionRunImpl extends MotionRun {
  _MotionRunImpl({
    int? id,
    required String owner,
    required List<int> targets,
    required DateTime startedAt,
    DateTime? completedAt,
    int? points,
  }) : super._(
         id: id,
         owner: owner,
         targets: targets,
         startedAt: startedAt,
         completedAt: completedAt,
         points: points,
       );

  /// Returns a shallow copy of this [MotionRun]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  MotionRun copyWith({
    Object? id = _Undefined,
    String? owner,
    List<int>? targets,
    DateTime? startedAt,
    DateTime? completedAt = const _isc.$UndefinedDateTime(),
    Object? points = _Undefined,
  }) {
    return MotionRun(
      id: id is int? ? id : this.id,
      owner: owner ?? this.owner,
      targets: targets ?? this.targets.map((e0) => e0).toList(),
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt is _isc.UndefinedSentinel
          ? this.completedAt
          : completedAt,
      points: points is int? ? points : this.points,
    );
  }
}
