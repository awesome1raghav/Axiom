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
import '../scan/equipment_record.dart' as _ihvuuv08;
import '../scan/product_lot.dart' as _if02ig6s;
import '../scan/scan_evidence.dart' as _i32qtbm7;
import '../scan/scan_product.dart' as _ix55qrj6;

/// What the server could establish about one scan, and what it could not.
abstract class ScanResolution
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ScanResolution._({
    required this.requestId,
    required this.observationId,
    required this.replayed,
    required this.status,
    required this.classification,
    required this.format,
    required this.rawPayload,
    this.checkDigitValid,
    required this.issues,
    this.gtin,
    this.lotCode,
    this.expiryDate,
    this.bestBeforeDate,
    this.dateStatus,
    this.product,
    this.lot,
    required this.otherLots,
    this.equipment,
    required this.evidence,
    required this.unknown,
    required this.scannedAt,
    required this.receivedAt,
    this.confirmedAt,
  });

  factory ScanResolution({
    required String requestId,
    required int observationId,
    required bool replayed,
    required String status,
    required String classification,
    required String format,
    required String rawPayload,
    bool? checkDigitValid,
    required List<String> issues,
    String? gtin,
    String? lotCode,
    String? expiryDate,
    String? bestBeforeDate,
    String? dateStatus,
    _ix55qrj6.ScanProduct? product,
    _if02ig6s.ProductLot? lot,
    required List<_if02ig6s.ProductLot> otherLots,
    _ihvuuv08.EquipmentRecord? equipment,
    required List<_i32qtbm7.ScanEvidence> evidence,
    required List<String> unknown,
    required DateTime scannedAt,
    required DateTime receivedAt,
    DateTime? confirmedAt,
  }) = _ScanResolutionImpl;

  factory ScanResolution.fromJson(Map<String, dynamic> jsonSerialization) {
    return ScanResolution(
      requestId: jsonSerialization['requestId'] as String,
      observationId: jsonSerialization['observationId'] as int,
      replayed: _isc.BoolJsonExtension.fromJson(jsonSerialization['replayed']),
      status: jsonSerialization['status'] as String,
      classification: jsonSerialization['classification'] as String,
      format: jsonSerialization['format'] as String,
      rawPayload: jsonSerialization['rawPayload'] as String,
      checkDigitValid: jsonSerialization['checkDigitValid'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(
              jsonSerialization['checkDigitValid'],
            ),
      issues: _igkz5b3x.Protocol().deserialize<List<String>>(
        jsonSerialization['issues'],
      ),
      gtin: jsonSerialization['gtin'] as String?,
      lotCode: jsonSerialization['lotCode'] as String?,
      expiryDate: jsonSerialization['expiryDate'] as String?,
      bestBeforeDate: jsonSerialization['bestBeforeDate'] as String?,
      dateStatus: jsonSerialization['dateStatus'] as String?,
      product: jsonSerialization['product'] == null
          ? null
          : _igkz5b3x.Protocol().deserialize<_ix55qrj6.ScanProduct>(
              jsonSerialization['product'],
            ),
      lot: jsonSerialization['lot'] == null
          ? null
          : _igkz5b3x.Protocol().deserialize<_if02ig6s.ProductLot>(
              jsonSerialization['lot'],
            ),
      otherLots: _igkz5b3x.Protocol().deserialize<List<_if02ig6s.ProductLot>>(
        jsonSerialization['otherLots'],
      ),
      equipment: jsonSerialization['equipment'] == null
          ? null
          : _igkz5b3x.Protocol().deserialize<_ihvuuv08.EquipmentRecord>(
              jsonSerialization['equipment'],
            ),
      evidence: _igkz5b3x.Protocol().deserialize<List<_i32qtbm7.ScanEvidence>>(
        jsonSerialization['evidence'],
      ),
      unknown: _igkz5b3x.Protocol().deserialize<List<String>>(
        jsonSerialization['unknown'],
      ),
      scannedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['scannedAt'],
      ),
      receivedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['receivedAt'],
      ),
      confirmedAt: jsonSerialization['confirmedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['confirmedAt'],
            ),
    );
  }

  String requestId;

  int observationId;

  /// True when this request ID was already stored and the stored result was
  /// returned instead of creating a second observation.
  bool replayed;

  /// pending_review or confirmed.
  String status;

  /// retail, gs1, equipment, unrecognized or invalid.
  String classification;

  String format;

  String rawPayload;

  bool? checkDigitValid;

  List<String> issues;

  String? gtin;

  String? lotCode;

  String? expiryDate;

  String? bestBeforeDate;

  /// expired, today or upcoming, judged on the server's date at receipt.
  String? dateStatus;

  _ix55qrj6.ScanProduct? product;

  _if02ig6s.ProductLot? lot;

  /// Other registered lots of the same product. A retail barcode cannot say
  /// which of these is in hand.
  List<_if02ig6s.ProductLot> otherLots;

  _ihvuuv08.EquipmentRecord? equipment;

  List<_i32qtbm7.ScanEvidence> evidence;

  /// Plain statements of what is not known, never filled with guesses.
  List<String> unknown;

  DateTime scannedAt;

  DateTime receivedAt;

  DateTime? confirmedAt;

  /// Returns a shallow copy of this [ScanResolution]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ScanResolution copyWith({
    String? requestId,
    int? observationId,
    bool? replayed,
    String? status,
    String? classification,
    String? format,
    String? rawPayload,
    bool? checkDigitValid,
    List<String>? issues,
    String? gtin,
    String? lotCode,
    String? expiryDate,
    String? bestBeforeDate,
    String? dateStatus,
    _ix55qrj6.ScanProduct? product = const _UndefinedScanResolution$product(),
    _if02ig6s.ProductLot? lot = const _UndefinedScanResolution$lot(),
    List<_if02ig6s.ProductLot>? otherLots,
    _ihvuuv08.EquipmentRecord? equipment =
        const _UndefinedScanResolution$equipment(),
    List<_i32qtbm7.ScanEvidence>? evidence,
    List<String>? unknown,
    DateTime? scannedAt,
    DateTime? receivedAt,
    DateTime? confirmedAt = const _isc.$UndefinedDateTime(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ScanResolution',
      'requestId': requestId,
      'observationId': observationId,
      'replayed': replayed,
      'status': status,
      'classification': classification,
      'format': format,
      'rawPayload': rawPayload,
      if (checkDigitValid != null) 'checkDigitValid': checkDigitValid,
      'issues': issues.toJson(),
      if (gtin != null) 'gtin': gtin,
      if (lotCode != null) 'lotCode': lotCode,
      if (expiryDate != null) 'expiryDate': expiryDate,
      if (bestBeforeDate != null) 'bestBeforeDate': bestBeforeDate,
      if (dateStatus != null) 'dateStatus': dateStatus,
      if (product != null) 'product': product?.toJson(),
      if (lot != null) 'lot': lot?.toJson(),
      'otherLots': otherLots.toJson(valueToJson: (v) => v.toJson()),
      if (equipment != null) 'equipment': equipment?.toJson(),
      'evidence': evidence.toJson(valueToJson: (v) => v.toJson()),
      'unknown': unknown.toJson(),
      'scannedAt': scannedAt.toJson(),
      'receivedAt': receivedAt.toJson(),
      if (confirmedAt != null) 'confirmedAt': confirmedAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ScanResolution',
      'requestId': requestId,
      'observationId': observationId,
      'replayed': replayed,
      'status': status,
      'classification': classification,
      'format': format,
      'rawPayload': rawPayload,
      if (checkDigitValid != null) 'checkDigitValid': checkDigitValid,
      'issues': issues.toJson(),
      if (gtin != null) 'gtin': gtin,
      if (lotCode != null) 'lotCode': lotCode,
      if (expiryDate != null) 'expiryDate': expiryDate,
      if (bestBeforeDate != null) 'bestBeforeDate': bestBeforeDate,
      if (dateStatus != null) 'dateStatus': dateStatus,
      if (product != null) 'product': product?.toJsonForProtocol(),
      if (lot != null) 'lot': lot?.toJsonForProtocol(),
      'otherLots': otherLots.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      if (equipment != null) 'equipment': equipment?.toJsonForProtocol(),
      'evidence': evidence.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'unknown': unknown.toJson(),
      'scannedAt': scannedAt.toJson(),
      'receivedAt': receivedAt.toJson(),
      if (confirmedAt != null) 'confirmedAt': confirmedAt?.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedScanResolution$product extends _isc.UndefinedSentinel
    implements _ix55qrj6.ScanProduct {
  const _UndefinedScanResolution$product();
}

class _UndefinedScanResolution$lot extends _isc.UndefinedSentinel
    implements _if02ig6s.ProductLot {
  const _UndefinedScanResolution$lot();
}

class _UndefinedScanResolution$equipment extends _isc.UndefinedSentinel
    implements _ihvuuv08.EquipmentRecord {
  const _UndefinedScanResolution$equipment();
}

class _ScanResolutionImpl extends ScanResolution {
  _ScanResolutionImpl({
    required String requestId,
    required int observationId,
    required bool replayed,
    required String status,
    required String classification,
    required String format,
    required String rawPayload,
    bool? checkDigitValid,
    required List<String> issues,
    String? gtin,
    String? lotCode,
    String? expiryDate,
    String? bestBeforeDate,
    String? dateStatus,
    _ix55qrj6.ScanProduct? product,
    _if02ig6s.ProductLot? lot,
    required List<_if02ig6s.ProductLot> otherLots,
    _ihvuuv08.EquipmentRecord? equipment,
    required List<_i32qtbm7.ScanEvidence> evidence,
    required List<String> unknown,
    required DateTime scannedAt,
    required DateTime receivedAt,
    DateTime? confirmedAt,
  }) : super._(
         requestId: requestId,
         observationId: observationId,
         replayed: replayed,
         status: status,
         classification: classification,
         format: format,
         rawPayload: rawPayload,
         checkDigitValid: checkDigitValid,
         issues: issues,
         gtin: gtin,
         lotCode: lotCode,
         expiryDate: expiryDate,
         bestBeforeDate: bestBeforeDate,
         dateStatus: dateStatus,
         product: product,
         lot: lot,
         otherLots: otherLots,
         equipment: equipment,
         evidence: evidence,
         unknown: unknown,
         scannedAt: scannedAt,
         receivedAt: receivedAt,
         confirmedAt: confirmedAt,
       );

  /// Returns a shallow copy of this [ScanResolution]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ScanResolution copyWith({
    String? requestId,
    int? observationId,
    bool? replayed,
    String? status,
    String? classification,
    String? format,
    String? rawPayload,
    Object? checkDigitValid = _Undefined,
    List<String>? issues,
    Object? gtin = _Undefined,
    Object? lotCode = _Undefined,
    Object? expiryDate = _Undefined,
    Object? bestBeforeDate = _Undefined,
    Object? dateStatus = _Undefined,
    _ix55qrj6.ScanProduct? product = const _UndefinedScanResolution$product(),
    _if02ig6s.ProductLot? lot = const _UndefinedScanResolution$lot(),
    List<_if02ig6s.ProductLot>? otherLots,
    _ihvuuv08.EquipmentRecord? equipment =
        const _UndefinedScanResolution$equipment(),
    List<_i32qtbm7.ScanEvidence>? evidence,
    List<String>? unknown,
    DateTime? scannedAt,
    DateTime? receivedAt,
    DateTime? confirmedAt = const _isc.$UndefinedDateTime(),
  }) {
    return ScanResolution(
      requestId: requestId ?? this.requestId,
      observationId: observationId ?? this.observationId,
      replayed: replayed ?? this.replayed,
      status: status ?? this.status,
      classification: classification ?? this.classification,
      format: format ?? this.format,
      rawPayload: rawPayload ?? this.rawPayload,
      checkDigitValid: checkDigitValid is bool?
          ? checkDigitValid
          : this.checkDigitValid,
      issues: issues ?? this.issues.map((e0) => e0).toList(),
      gtin: gtin is String? ? gtin : this.gtin,
      lotCode: lotCode is String? ? lotCode : this.lotCode,
      expiryDate: expiryDate is String? ? expiryDate : this.expiryDate,
      bestBeforeDate: bestBeforeDate is String?
          ? bestBeforeDate
          : this.bestBeforeDate,
      dateStatus: dateStatus is String? ? dateStatus : this.dateStatus,
      product: product is _isc.UndefinedSentinel
          ? this.product?.copyWith()
          : product,
      lot: lot is _isc.UndefinedSentinel ? this.lot?.copyWith() : lot,
      otherLots:
          otherLots ?? this.otherLots.map((e0) => e0.copyWith()).toList(),
      equipment: equipment is _isc.UndefinedSentinel
          ? this.equipment?.copyWith()
          : equipment,
      evidence: evidence ?? this.evidence.map((e0) => e0.copyWith()).toList(),
      unknown: unknown ?? this.unknown.map((e0) => e0).toList(),
      scannedAt: scannedAt ?? this.scannedAt,
      receivedAt: receivedAt ?? this.receivedAt,
      confirmedAt: confirmedAt is _isc.UndefinedSentinel
          ? this.confirmedAt
          : confirmedAt,
    );
  }
}
