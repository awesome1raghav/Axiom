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
import '../inspection/inspection_content.dart' as _ix6513hf;

abstract class InspectionEntry
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  InspectionEntry._({
    required this.sessionKey,
    required this.createdAt,
    required this.updatedAt,
    required this.version,
    required this.content,
  });

  factory InspectionEntry({
    required String sessionKey,
    required DateTime createdAt,
    required DateTime updatedAt,
    required int version,
    required _ix6513hf.InspectionContent content,
  }) = _InspectionEntryImpl;

  factory InspectionEntry.fromJson(Map<String, dynamic> jsonSerialization) {
    return InspectionEntry(
      sessionKey: jsonSerialization['sessionKey'] as String,
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      updatedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['updatedAt'],
      ),
      version: jsonSerialization['version'] as int,
      content: _igkz5b3x.Protocol().deserialize<_ix6513hf.InspectionContent>(
        jsonSerialization['content'],
      ),
    );
  }

  String sessionKey;

  DateTime createdAt;

  DateTime updatedAt;

  int version;

  _ix6513hf.InspectionContent content;

  /// Returns a shallow copy of this [InspectionEntry]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  InspectionEntry copyWith({
    String? sessionKey,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? version,
    _ix6513hf.InspectionContent? content,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'InspectionEntry',
      'sessionKey': sessionKey,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
      'version': version,
      'content': content.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'InspectionEntry',
      'sessionKey': sessionKey,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
      'version': version,
      'content': content.toJsonForProtocol(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _InspectionEntryImpl extends InspectionEntry {
  _InspectionEntryImpl({
    required String sessionKey,
    required DateTime createdAt,
    required DateTime updatedAt,
    required int version,
    required _ix6513hf.InspectionContent content,
  }) : super._(
         sessionKey: sessionKey,
         createdAt: createdAt,
         updatedAt: updatedAt,
         version: version,
         content: content,
       );

  /// Returns a shallow copy of this [InspectionEntry]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  InspectionEntry copyWith({
    String? sessionKey,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? version,
    _ix6513hf.InspectionContent? content,
  }) {
    return InspectionEntry(
      sessionKey: sessionKey ?? this.sessionKey,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      version: version ?? this.version,
      content: content ?? this.content.copyWith(),
    );
  }
}
