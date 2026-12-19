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

abstract class InspectionAnswer
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  InspectionAnswer._({
    required this.text,
    required this.componentId,
    required this.sourceIds,
    required this.isSample,
  });

  factory InspectionAnswer({
    required String text,
    required String componentId,
    required List<String> sourceIds,
    required bool isSample,
  }) = _InspectionAnswerImpl;

  factory InspectionAnswer.fromJson(Map<String, dynamic> jsonSerialization) {
    return InspectionAnswer(
      text: jsonSerialization['text'] as String,
      componentId: jsonSerialization['componentId'] as String,
      sourceIds: _igkz5b3x.Protocol().deserialize<List<String>>(
        jsonSerialization['sourceIds'],
      ),
      isSample: _isc.BoolJsonExtension.fromJson(jsonSerialization['isSample']),
    );
  }

  String text;

  String componentId;

  List<String> sourceIds;

  bool isSample;

  /// Returns a shallow copy of this [InspectionAnswer]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  InspectionAnswer copyWith({
    String? text,
    String? componentId,
    List<String>? sourceIds,
    bool? isSample,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'InspectionAnswer',
      'text': text,
      'componentId': componentId,
      'sourceIds': sourceIds.toJson(),
      'isSample': isSample,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'InspectionAnswer',
      'text': text,
      'componentId': componentId,
      'sourceIds': sourceIds.toJson(),
      'isSample': isSample,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _InspectionAnswerImpl extends InspectionAnswer {
  _InspectionAnswerImpl({
    required String text,
    required String componentId,
    required List<String> sourceIds,
    required bool isSample,
  }) : super._(
         text: text,
         componentId: componentId,
         sourceIds: sourceIds,
         isSample: isSample,
       );

  /// Returns a shallow copy of this [InspectionAnswer]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  InspectionAnswer copyWith({
    String? text,
    String? componentId,
    List<String>? sourceIds,
    bool? isSample,
  }) {
    return InspectionAnswer(
      text: text ?? this.text,
      componentId: componentId ?? this.componentId,
      sourceIds: sourceIds ?? this.sourceIds.map((e0) => e0).toList(),
      isSample: isSample ?? this.isSample,
    );
  }
}
