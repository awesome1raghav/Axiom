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

abstract class InspectionMeasurement
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  InspectionMeasurement._({
    required this.measurementId,
    required this.quantity,
    required this.value,
    required this.unit,
    required this.origin,
    required this.recordedAt,
    this.componentId,
    this.conditions,
    this.instrumentName,
  });

  factory InspectionMeasurement({
    required String measurementId,
    required String quantity,
    required double value,
    required String unit,
    required String origin,
    required DateTime recordedAt,
    String? componentId,
    String? conditions,
    String? instrumentName,
  }) = _InspectionMeasurementImpl;

  factory InspectionMeasurement.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return InspectionMeasurement(
      measurementId: jsonSerialization['measurementId'] as String,
      quantity: jsonSerialization['quantity'] as String,
      value: (jsonSerialization['value'] as num).toDouble(),
      unit: jsonSerialization['unit'] as String,
      origin: jsonSerialization['origin'] as String,
      recordedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['recordedAt'],
      ),
      componentId: jsonSerialization['componentId'] as String?,
      conditions: jsonSerialization['conditions'] as String?,
      instrumentName: jsonSerialization['instrumentName'] as String?,
    );
  }

  String measurementId;

  String quantity;

  double value;

  String unit;

  String origin;

  DateTime recordedAt;

  String? componentId;

  String? conditions;

  String? instrumentName;

  /// Returns a shallow copy of this [InspectionMeasurement]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  InspectionMeasurement copyWith({
    String? measurementId,
    String? quantity,
    double? value,
    String? unit,
    String? origin,
    DateTime? recordedAt,
    String? componentId,
    String? conditions,
    String? instrumentName,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'InspectionMeasurement',
      'measurementId': measurementId,
      'quantity': quantity,
      'value': value,
      'unit': unit,
      'origin': origin,
      'recordedAt': recordedAt.toJson(),
      if (componentId != null) 'componentId': componentId,
      if (conditions != null) 'conditions': conditions,
      if (instrumentName != null) 'instrumentName': instrumentName,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'InspectionMeasurement',
      'measurementId': measurementId,
      'quantity': quantity,
      'value': value,
      'unit': unit,
      'origin': origin,
      'recordedAt': recordedAt.toJson(),
      if (componentId != null) 'componentId': componentId,
      if (conditions != null) 'conditions': conditions,
      if (instrumentName != null) 'instrumentName': instrumentName,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _InspectionMeasurementImpl extends InspectionMeasurement {
  _InspectionMeasurementImpl({
    required String measurementId,
    required String quantity,
    required double value,
    required String unit,
    required String origin,
    required DateTime recordedAt,
    String? componentId,
    String? conditions,
    String? instrumentName,
  }) : super._(
         measurementId: measurementId,
         quantity: quantity,
         value: value,
         unit: unit,
         origin: origin,
         recordedAt: recordedAt,
         componentId: componentId,
         conditions: conditions,
         instrumentName: instrumentName,
       );

  /// Returns a shallow copy of this [InspectionMeasurement]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  InspectionMeasurement copyWith({
    String? measurementId,
    String? quantity,
    double? value,
    String? unit,
    String? origin,
    DateTime? recordedAt,
    Object? componentId = _Undefined,
    Object? conditions = _Undefined,
    Object? instrumentName = _Undefined,
  }) {
    return InspectionMeasurement(
      measurementId: measurementId ?? this.measurementId,
      quantity: quantity ?? this.quantity,
      value: value ?? this.value,
      unit: unit ?? this.unit,
      origin: origin ?? this.origin,
      recordedAt: recordedAt ?? this.recordedAt,
      componentId: componentId is String? ? componentId : this.componentId,
      conditions: conditions is String? ? conditions : this.conditions,
      instrumentName: instrumentName is String?
          ? instrumentName
          : this.instrumentName,
    );
  }
}
