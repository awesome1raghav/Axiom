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

/// A registered equipment unit, found through the QR label on it.
abstract class EquipmentRecord
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  EquipmentRecord._({
    this.id,
    required this.labelCode,
    required this.name,
    required this.referenceId,
    this.revision,
    this.serial,
    required this.source,
    required this.isDemo,
  });

  factory EquipmentRecord({
    int? id,
    required String labelCode,
    required String name,
    required String referenceId,
    String? revision,
    String? serial,
    required String source,
    required bool isDemo,
  }) = _EquipmentRecordImpl;

  factory EquipmentRecord.fromJson(Map<String, dynamic> jsonSerialization) {
    return EquipmentRecord(
      id: jsonSerialization['id'] as int?,
      labelCode: jsonSerialization['labelCode'] as String,
      name: jsonSerialization['name'] as String,
      referenceId: jsonSerialization['referenceId'] as String,
      revision: jsonSerialization['revision'] as String?,
      serial: jsonSerialization['serial'] as String?,
      source: jsonSerialization['source'] as String,
      isDemo: _isc.BoolJsonExtension.fromJson(jsonSerialization['isDemo']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  /// The exact payload of the unit's QR label.
  String labelCode;

  String name;

  /// The library reference this unit is an instance of.
  String referenceId;

  String? revision;

  String? serial;

  String source;

  bool isDemo;

  /// Returns a shallow copy of this [EquipmentRecord]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  EquipmentRecord copyWith({
    int? id,
    String? labelCode,
    String? name,
    String? referenceId,
    String? revision,
    String? serial,
    String? source,
    bool? isDemo,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'EquipmentRecord',
      if (id != null) 'id': id,
      'labelCode': labelCode,
      'name': name,
      'referenceId': referenceId,
      if (revision != null) 'revision': revision,
      if (serial != null) 'serial': serial,
      'source': source,
      'isDemo': isDemo,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'EquipmentRecord',
      if (id != null) 'id': id,
      'labelCode': labelCode,
      'name': name,
      'referenceId': referenceId,
      if (revision != null) 'revision': revision,
      if (serial != null) 'serial': serial,
      'source': source,
      'isDemo': isDemo,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _EquipmentRecordImpl extends EquipmentRecord {
  _EquipmentRecordImpl({
    int? id,
    required String labelCode,
    required String name,
    required String referenceId,
    String? revision,
    String? serial,
    required String source,
    required bool isDemo,
  }) : super._(
         id: id,
         labelCode: labelCode,
         name: name,
         referenceId: referenceId,
         revision: revision,
         serial: serial,
         source: source,
         isDemo: isDemo,
       );

  /// Returns a shallow copy of this [EquipmentRecord]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  EquipmentRecord copyWith({
    Object? id = _Undefined,
    String? labelCode,
    String? name,
    String? referenceId,
    Object? revision = _Undefined,
    Object? serial = _Undefined,
    String? source,
    bool? isDemo,
  }) {
    return EquipmentRecord(
      id: id is int? ? id : this.id,
      labelCode: labelCode ?? this.labelCode,
      name: name ?? this.name,
      referenceId: referenceId ?? this.referenceId,
      revision: revision is String? ? revision : this.revision,
      serial: serial is String? ? serial : this.serial,
      source: source ?? this.source,
      isDemo: isDemo ?? this.isDemo,
    );
  }
}
