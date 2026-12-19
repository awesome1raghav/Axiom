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

abstract class InspectionCapture
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  InspectionCapture._({
    required this.captureId,
    required this.origin,
    required this.capturedAt,
    this.sampleAsset,
    required this.redactionState,
    this.note,
  });

  factory InspectionCapture({
    required String captureId,
    required String origin,
    required DateTime capturedAt,
    String? sampleAsset,
    required String redactionState,
    String? note,
  }) = _InspectionCaptureImpl;

  factory InspectionCapture.fromJson(Map<String, dynamic> jsonSerialization) {
    return InspectionCapture(
      captureId: jsonSerialization['captureId'] as String,
      origin: jsonSerialization['origin'] as String,
      capturedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['capturedAt'],
      ),
      sampleAsset: jsonSerialization['sampleAsset'] as String?,
      redactionState: jsonSerialization['redactionState'] as String,
      note: jsonSerialization['note'] as String?,
    );
  }

  String captureId;

  String origin;

  DateTime capturedAt;

  String? sampleAsset;

  String redactionState;

  String? note;

  /// Returns a shallow copy of this [InspectionCapture]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  InspectionCapture copyWith({
    String? captureId,
    String? origin,
    DateTime? capturedAt,
    String? sampleAsset,
    String? redactionState,
    String? note,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'InspectionCapture',
      'captureId': captureId,
      'origin': origin,
      'capturedAt': capturedAt.toJson(),
      if (sampleAsset != null) 'sampleAsset': sampleAsset,
      'redactionState': redactionState,
      if (note != null) 'note': note,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'InspectionCapture',
      'captureId': captureId,
      'origin': origin,
      'capturedAt': capturedAt.toJson(),
      if (sampleAsset != null) 'sampleAsset': sampleAsset,
      'redactionState': redactionState,
      if (note != null) 'note': note,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _InspectionCaptureImpl extends InspectionCapture {
  _InspectionCaptureImpl({
    required String captureId,
    required String origin,
    required DateTime capturedAt,
    String? sampleAsset,
    required String redactionState,
    String? note,
  }) : super._(
         captureId: captureId,
         origin: origin,
         capturedAt: capturedAt,
         sampleAsset: sampleAsset,
         redactionState: redactionState,
         note: note,
       );

  /// Returns a shallow copy of this [InspectionCapture]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  InspectionCapture copyWith({
    String? captureId,
    String? origin,
    DateTime? capturedAt,
    Object? sampleAsset = _Undefined,
    String? redactionState,
    Object? note = _Undefined,
  }) {
    return InspectionCapture(
      captureId: captureId ?? this.captureId,
      origin: origin ?? this.origin,
      capturedAt: capturedAt ?? this.capturedAt,
      sampleAsset: sampleAsset is String? ? sampleAsset : this.sampleAsset,
      redactionState: redactionState ?? this.redactionState,
      note: note is String? ? note : this.note,
    );
  }
}
