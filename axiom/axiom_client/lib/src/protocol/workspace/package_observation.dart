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
import '../workspace/date_candidate.dart' as _iyj52big;

/// One physical package seen by one workspace member, with its printed
/// date evidence. Never merged with another package by GTIN alone.
abstract class PackageObservation
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  PackageObservation._({
    this.id,
    required this.workspaceId,
    required this.packageId,
    required this.authorId,
    required this.capturedAt,
    required this.receivedAt,
    this.rawBarcode,
    this.barcodeFormat,
    this.gtin,
    this.lotCode,
    this.lotId,
    this.productName,
    this.barcodeDate,
    this.printedText,
    required this.sourceType,
    this.ocrEngine,
    required this.candidates,
    this.candidateDate,
    this.candidateKind,
    this.candidatePrecision,
    required this.issues,
    required this.status,
    this.confirmedDate,
    this.confirmedKind,
    this.confirmedPrecision,
    this.reviewedBy,
    this.reviewedAt,
    required this.version,
    this.cropPath,
    this.cropMime,
  });

  factory PackageObservation({
    int? id,
    required int workspaceId,
    required String packageId,
    required String authorId,
    required DateTime capturedAt,
    required DateTime receivedAt,
    String? rawBarcode,
    String? barcodeFormat,
    String? gtin,
    String? lotCode,
    int? lotId,
    String? productName,
    String? barcodeDate,
    String? printedText,
    required String sourceType,
    String? ocrEngine,
    required List<_iyj52big.DateCandidate> candidates,
    String? candidateDate,
    String? candidateKind,
    String? candidatePrecision,
    required List<String> issues,
    required String status,
    String? confirmedDate,
    String? confirmedKind,
    String? confirmedPrecision,
    String? reviewedBy,
    DateTime? reviewedAt,
    required int version,
    String? cropPath,
    String? cropMime,
  }) = _PackageObservationImpl;

  factory PackageObservation.fromJson(Map<String, dynamic> jsonSerialization) {
    return PackageObservation(
      id: jsonSerialization['id'] as int?,
      workspaceId: jsonSerialization['workspaceId'] as int,
      packageId: jsonSerialization['packageId'] as String,
      authorId: jsonSerialization['authorId'] as String,
      capturedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['capturedAt'],
      ),
      receivedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['receivedAt'],
      ),
      rawBarcode: jsonSerialization['rawBarcode'] as String?,
      barcodeFormat: jsonSerialization['barcodeFormat'] as String?,
      gtin: jsonSerialization['gtin'] as String?,
      lotCode: jsonSerialization['lotCode'] as String?,
      lotId: jsonSerialization['lotId'] as int?,
      productName: jsonSerialization['productName'] as String?,
      barcodeDate: jsonSerialization['barcodeDate'] as String?,
      printedText: jsonSerialization['printedText'] as String?,
      sourceType: jsonSerialization['sourceType'] as String,
      ocrEngine: jsonSerialization['ocrEngine'] as String?,
      candidates: _igkz5b3x.Protocol()
          .deserialize<List<_iyj52big.DateCandidate>>(
            jsonSerialization['candidates'],
          ),
      candidateDate: jsonSerialization['candidateDate'] as String?,
      candidateKind: jsonSerialization['candidateKind'] as String?,
      candidatePrecision: jsonSerialization['candidatePrecision'] as String?,
      issues: _igkz5b3x.Protocol().deserialize<List<String>>(
        jsonSerialization['issues'],
      ),
      status: jsonSerialization['status'] as String,
      confirmedDate: jsonSerialization['confirmedDate'] as String?,
      confirmedKind: jsonSerialization['confirmedKind'] as String?,
      confirmedPrecision: jsonSerialization['confirmedPrecision'] as String?,
      reviewedBy: jsonSerialization['reviewedBy'] as String?,
      reviewedAt: jsonSerialization['reviewedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['reviewedAt'],
            ),
      version: jsonSerialization['version'] as int,
      cropPath: jsonSerialization['cropPath'] as String?,
      cropMime: jsonSerialization['cropMime'] as String?,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int workspaceId;

  /// Generated by the app once per physical package; retries reuse it.
  String packageId;

  String authorId;

  DateTime capturedAt;

  DateTime receivedAt;

  String? rawBarcode;

  String? barcodeFormat;

  String? gtin;

  /// From the barcode only. Null means the batch is unknown.
  String? lotCode;

  int? lotId;

  String? productName;

  /// Expiry or best-before carried by a GS1 barcode, if any.
  String? barcodeDate;

  /// The original recognised or typed text, kept even after review.
  String? printedText;

  /// ocr, manual or barcode_only.
  String sourceType;

  String? ocrEngine;

  List<_iyj52big.DateCandidate> candidates;

  /// Server's proposal; never approved by itself.
  String? candidateDate;

  String? candidateKind;

  String? candidatePrecision;

  List<String> issues;

  /// pending_review or confirmed.
  String status;

  String? confirmedDate;

  String? confirmedKind;

  String? confirmedPrecision;

  String? reviewedBy;

  DateTime? reviewedAt;

  /// Increases on every review, so a stale edit is refused.
  int version;

  /// Private storage path; never a public URL.
  String? cropPath;

  String? cropMime;

  /// Returns a shallow copy of this [PackageObservation]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  PackageObservation copyWith({
    int? id,
    int? workspaceId,
    String? packageId,
    String? authorId,
    DateTime? capturedAt,
    DateTime? receivedAt,
    String? rawBarcode,
    String? barcodeFormat,
    String? gtin,
    String? lotCode,
    int? lotId,
    String? productName,
    String? barcodeDate,
    String? printedText,
    String? sourceType,
    String? ocrEngine,
    List<_iyj52big.DateCandidate>? candidates,
    String? candidateDate,
    String? candidateKind,
    String? candidatePrecision,
    List<String>? issues,
    String? status,
    String? confirmedDate,
    String? confirmedKind,
    String? confirmedPrecision,
    String? reviewedBy,
    DateTime? reviewedAt = const _isc.$UndefinedDateTime(),
    int? version,
    String? cropPath,
    String? cropMime,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PackageObservation',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      'packageId': packageId,
      'authorId': authorId,
      'capturedAt': capturedAt.toJson(),
      'receivedAt': receivedAt.toJson(),
      if (rawBarcode != null) 'rawBarcode': rawBarcode,
      if (barcodeFormat != null) 'barcodeFormat': barcodeFormat,
      if (gtin != null) 'gtin': gtin,
      if (lotCode != null) 'lotCode': lotCode,
      if (lotId != null) 'lotId': lotId,
      if (productName != null) 'productName': productName,
      if (barcodeDate != null) 'barcodeDate': barcodeDate,
      if (printedText != null) 'printedText': printedText,
      'sourceType': sourceType,
      if (ocrEngine != null) 'ocrEngine': ocrEngine,
      'candidates': candidates.toJson(valueToJson: (v) => v.toJson()),
      if (candidateDate != null) 'candidateDate': candidateDate,
      if (candidateKind != null) 'candidateKind': candidateKind,
      if (candidatePrecision != null) 'candidatePrecision': candidatePrecision,
      'issues': issues.toJson(),
      'status': status,
      if (confirmedDate != null) 'confirmedDate': confirmedDate,
      if (confirmedKind != null) 'confirmedKind': confirmedKind,
      if (confirmedPrecision != null) 'confirmedPrecision': confirmedPrecision,
      if (reviewedBy != null) 'reviewedBy': reviewedBy,
      if (reviewedAt != null) 'reviewedAt': reviewedAt?.toJson(),
      'version': version,
      if (cropPath != null) 'cropPath': cropPath,
      if (cropMime != null) 'cropMime': cropMime,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PackageObservation',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      'packageId': packageId,
      'authorId': authorId,
      'capturedAt': capturedAt.toJson(),
      'receivedAt': receivedAt.toJson(),
      if (rawBarcode != null) 'rawBarcode': rawBarcode,
      if (barcodeFormat != null) 'barcodeFormat': barcodeFormat,
      if (gtin != null) 'gtin': gtin,
      if (lotCode != null) 'lotCode': lotCode,
      if (lotId != null) 'lotId': lotId,
      if (productName != null) 'productName': productName,
      if (barcodeDate != null) 'barcodeDate': barcodeDate,
      if (printedText != null) 'printedText': printedText,
      'sourceType': sourceType,
      if (ocrEngine != null) 'ocrEngine': ocrEngine,
      'candidates': candidates.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      if (candidateDate != null) 'candidateDate': candidateDate,
      if (candidateKind != null) 'candidateKind': candidateKind,
      if (candidatePrecision != null) 'candidatePrecision': candidatePrecision,
      'issues': issues.toJson(),
      'status': status,
      if (confirmedDate != null) 'confirmedDate': confirmedDate,
      if (confirmedKind != null) 'confirmedKind': confirmedKind,
      if (confirmedPrecision != null) 'confirmedPrecision': confirmedPrecision,
      if (reviewedBy != null) 'reviewedBy': reviewedBy,
      if (reviewedAt != null) 'reviewedAt': reviewedAt?.toJson(),
      'version': version,
      if (cropPath != null) 'cropPath': cropPath,
      if (cropMime != null) 'cropMime': cropMime,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PackageObservationImpl extends PackageObservation {
  _PackageObservationImpl({
    int? id,
    required int workspaceId,
    required String packageId,
    required String authorId,
    required DateTime capturedAt,
    required DateTime receivedAt,
    String? rawBarcode,
    String? barcodeFormat,
    String? gtin,
    String? lotCode,
    int? lotId,
    String? productName,
    String? barcodeDate,
    String? printedText,
    required String sourceType,
    String? ocrEngine,
    required List<_iyj52big.DateCandidate> candidates,
    String? candidateDate,
    String? candidateKind,
    String? candidatePrecision,
    required List<String> issues,
    required String status,
    String? confirmedDate,
    String? confirmedKind,
    String? confirmedPrecision,
    String? reviewedBy,
    DateTime? reviewedAt,
    required int version,
    String? cropPath,
    String? cropMime,
  }) : super._(
         id: id,
         workspaceId: workspaceId,
         packageId: packageId,
         authorId: authorId,
         capturedAt: capturedAt,
         receivedAt: receivedAt,
         rawBarcode: rawBarcode,
         barcodeFormat: barcodeFormat,
         gtin: gtin,
         lotCode: lotCode,
         lotId: lotId,
         productName: productName,
         barcodeDate: barcodeDate,
         printedText: printedText,
         sourceType: sourceType,
         ocrEngine: ocrEngine,
         candidates: candidates,
         candidateDate: candidateDate,
         candidateKind: candidateKind,
         candidatePrecision: candidatePrecision,
         issues: issues,
         status: status,
         confirmedDate: confirmedDate,
         confirmedKind: confirmedKind,
         confirmedPrecision: confirmedPrecision,
         reviewedBy: reviewedBy,
         reviewedAt: reviewedAt,
         version: version,
         cropPath: cropPath,
         cropMime: cropMime,
       );

  /// Returns a shallow copy of this [PackageObservation]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  PackageObservation copyWith({
    Object? id = _Undefined,
    int? workspaceId,
    String? packageId,
    String? authorId,
    DateTime? capturedAt,
    DateTime? receivedAt,
    Object? rawBarcode = _Undefined,
    Object? barcodeFormat = _Undefined,
    Object? gtin = _Undefined,
    Object? lotCode = _Undefined,
    Object? lotId = _Undefined,
    Object? productName = _Undefined,
    Object? barcodeDate = _Undefined,
    Object? printedText = _Undefined,
    String? sourceType,
    Object? ocrEngine = _Undefined,
    List<_iyj52big.DateCandidate>? candidates,
    Object? candidateDate = _Undefined,
    Object? candidateKind = _Undefined,
    Object? candidatePrecision = _Undefined,
    List<String>? issues,
    String? status,
    Object? confirmedDate = _Undefined,
    Object? confirmedKind = _Undefined,
    Object? confirmedPrecision = _Undefined,
    Object? reviewedBy = _Undefined,
    DateTime? reviewedAt = const _isc.$UndefinedDateTime(),
    int? version,
    Object? cropPath = _Undefined,
    Object? cropMime = _Undefined,
  }) {
    return PackageObservation(
      id: id is int? ? id : this.id,
      workspaceId: workspaceId ?? this.workspaceId,
      packageId: packageId ?? this.packageId,
      authorId: authorId ?? this.authorId,
      capturedAt: capturedAt ?? this.capturedAt,
      receivedAt: receivedAt ?? this.receivedAt,
      rawBarcode: rawBarcode is String? ? rawBarcode : this.rawBarcode,
      barcodeFormat: barcodeFormat is String?
          ? barcodeFormat
          : this.barcodeFormat,
      gtin: gtin is String? ? gtin : this.gtin,
      lotCode: lotCode is String? ? lotCode : this.lotCode,
      lotId: lotId is int? ? lotId : this.lotId,
      productName: productName is String? ? productName : this.productName,
      barcodeDate: barcodeDate is String? ? barcodeDate : this.barcodeDate,
      printedText: printedText is String? ? printedText : this.printedText,
      sourceType: sourceType ?? this.sourceType,
      ocrEngine: ocrEngine is String? ? ocrEngine : this.ocrEngine,
      candidates:
          candidates ?? this.candidates.map((e0) => e0.copyWith()).toList(),
      candidateDate: candidateDate is String?
          ? candidateDate
          : this.candidateDate,
      candidateKind: candidateKind is String?
          ? candidateKind
          : this.candidateKind,
      candidatePrecision: candidatePrecision is String?
          ? candidatePrecision
          : this.candidatePrecision,
      issues: issues ?? this.issues.map((e0) => e0).toList(),
      status: status ?? this.status,
      confirmedDate: confirmedDate is String?
          ? confirmedDate
          : this.confirmedDate,
      confirmedKind: confirmedKind is String?
          ? confirmedKind
          : this.confirmedKind,
      confirmedPrecision: confirmedPrecision is String?
          ? confirmedPrecision
          : this.confirmedPrecision,
      reviewedBy: reviewedBy is String? ? reviewedBy : this.reviewedBy,
      reviewedAt: reviewedAt is _isc.UndefinedSentinel
          ? this.reviewedAt
          : reviewedAt,
      version: version ?? this.version,
      cropPath: cropPath is String? ? cropPath : this.cropPath,
      cropMime: cropMime is String? ? cropMime : this.cropMime,
    );
  }
}
