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
import 'dart:async' as _ida;
import 'package:axiom_server/src/generated/protocol.dart' as _i3t61h49;
import 'package:serverpod/serverpod.dart' as _is;
import '../workspace/date_candidate.dart' as _iyj52big;

/// One physical package seen by one workspace member, with its printed
/// date evidence. Never merged with another package by GTIN alone.
abstract class PackageObservation
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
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
      capturedAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['capturedAt'],
      ),
      receivedAt: _is.DateTimeJsonExtension.fromJson(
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
      candidates: _i3t61h49.Protocol()
          .deserialize<List<_iyj52big.DateCandidate>>(
            jsonSerialization['candidates'],
          ),
      candidateDate: jsonSerialization['candidateDate'] as String?,
      candidateKind: jsonSerialization['candidateKind'] as String?,
      candidatePrecision: jsonSerialization['candidatePrecision'] as String?,
      issues: _i3t61h49.Protocol().deserialize<List<String>>(
        jsonSerialization['issues'],
      ),
      status: jsonSerialization['status'] as String,
      confirmedDate: jsonSerialization['confirmedDate'] as String?,
      confirmedKind: jsonSerialization['confirmedKind'] as String?,
      confirmedPrecision: jsonSerialization['confirmedPrecision'] as String?,
      reviewedBy: jsonSerialization['reviewedBy'] as String?,
      reviewedAt: jsonSerialization['reviewedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['reviewedAt']),
      version: jsonSerialization['version'] as int,
      cropPath: jsonSerialization['cropPath'] as String?,
      cropMime: jsonSerialization['cropMime'] as String?,
    );
  }

  static final t = PackageObservationTable();

  static const db = PackageObservationRepository._();

  @override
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

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [PackageObservation]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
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
    DateTime? reviewedAt = const _is.$UndefinedDateTime(),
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

  static PackageObservationInclude include() {
    return PackageObservationInclude._();
  }

  static PackageObservationIncludeList includeList({
    _is.WhereExpressionBuilder<PackageObservationTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PackageObservationTable>? orderBy,
    _is.OrderByListBuilder<PackageObservationTable>? orderByList,
    PackageObservationInclude? include,
  }) {
    return PackageObservationIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(PackageObservation.t),
      orderByList: orderByList?.call(PackageObservation.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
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
  @_is.useResult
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
    DateTime? reviewedAt = const _is.$UndefinedDateTime(),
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
      reviewedAt: reviewedAt is _is.UndefinedSentinel
          ? this.reviewedAt
          : reviewedAt,
      version: version ?? this.version,
      cropPath: cropPath is String? ? cropPath : this.cropPath,
      cropMime: cropMime is String? ? cropMime : this.cropMime,
    );
  }
}

class PackageObservationUpdateTable
    extends _is.UpdateTable<PackageObservationTable> {
  PackageObservationUpdateTable(super.table);

  _is.ColumnValue<int, int> workspaceId(int value) => _is.ColumnValue(
    table.workspaceId,
    value,
  );

  _is.ColumnValue<String, String> packageId(String value) => _is.ColumnValue(
    table.packageId,
    value,
  );

  _is.ColumnValue<String, String> authorId(String value) => _is.ColumnValue(
    table.authorId,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> capturedAt(DateTime value) =>
      _is.ColumnValue(
        table.capturedAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> receivedAt(DateTime value) =>
      _is.ColumnValue(
        table.receivedAt,
        value,
      );

  _is.ColumnValue<String, String> rawBarcode(String? value) => _is.ColumnValue(
    table.rawBarcode,
    value,
  );

  _is.ColumnValue<String, String> barcodeFormat(String? value) =>
      _is.ColumnValue(
        table.barcodeFormat,
        value,
      );

  _is.ColumnValue<String, String> gtin(String? value) => _is.ColumnValue(
    table.gtin,
    value,
  );

  _is.ColumnValue<String, String> lotCode(String? value) => _is.ColumnValue(
    table.lotCode,
    value,
  );

  _is.ColumnValue<int, int> lotId(int? value) => _is.ColumnValue(
    table.lotId,
    value,
  );

  _is.ColumnValue<String, String> productName(String? value) => _is.ColumnValue(
    table.productName,
    value,
  );

  _is.ColumnValue<String, String> barcodeDate(String? value) => _is.ColumnValue(
    table.barcodeDate,
    value,
  );

  _is.ColumnValue<String, String> printedText(String? value) => _is.ColumnValue(
    table.printedText,
    value,
  );

  _is.ColumnValue<String, String> sourceType(String value) => _is.ColumnValue(
    table.sourceType,
    value,
  );

  _is.ColumnValue<String, String> ocrEngine(String? value) => _is.ColumnValue(
    table.ocrEngine,
    value,
  );

  _is.ColumnValue<List<_iyj52big.DateCandidate>, List<_iyj52big.DateCandidate>>
  candidates(List<_iyj52big.DateCandidate> value) => _is.ColumnValue(
    table.candidates,
    value,
  );

  _is.ColumnValue<String, String> candidateDate(String? value) =>
      _is.ColumnValue(
        table.candidateDate,
        value,
      );

  _is.ColumnValue<String, String> candidateKind(String? value) =>
      _is.ColumnValue(
        table.candidateKind,
        value,
      );

  _is.ColumnValue<String, String> candidatePrecision(String? value) =>
      _is.ColumnValue(
        table.candidatePrecision,
        value,
      );

  _is.ColumnValue<List<String>, List<String>> issues(List<String> value) =>
      _is.ColumnValue(
        table.issues,
        value,
      );

  _is.ColumnValue<String, String> status(String value) => _is.ColumnValue(
    table.status,
    value,
  );

  _is.ColumnValue<String, String> confirmedDate(String? value) =>
      _is.ColumnValue(
        table.confirmedDate,
        value,
      );

  _is.ColumnValue<String, String> confirmedKind(String? value) =>
      _is.ColumnValue(
        table.confirmedKind,
        value,
      );

  _is.ColumnValue<String, String> confirmedPrecision(String? value) =>
      _is.ColumnValue(
        table.confirmedPrecision,
        value,
      );

  _is.ColumnValue<String, String> reviewedBy(String? value) => _is.ColumnValue(
    table.reviewedBy,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> reviewedAt(DateTime? value) =>
      _is.ColumnValue(
        table.reviewedAt,
        value,
      );

  _is.ColumnValue<int, int> version(int value) => _is.ColumnValue(
    table.version,
    value,
  );

  _is.ColumnValue<String, String> cropPath(String? value) => _is.ColumnValue(
    table.cropPath,
    value,
  );

  _is.ColumnValue<String, String> cropMime(String? value) => _is.ColumnValue(
    table.cropMime,
    value,
  );
}

class PackageObservationTable extends _is.Table<int?> {
  PackageObservationTable({super.tableRelation})
    : super(tableName: 'axiom_package_observation') {
    updateTable = PackageObservationUpdateTable(this);
    workspaceId = _is.ColumnInt(
      'workspaceId',
      this,
    );
    packageId = _is.ColumnString(
      'packageId',
      this,
    );
    authorId = _is.ColumnString(
      'authorId',
      this,
    );
    capturedAt = _is.ColumnDateTime(
      'capturedAt',
      this,
    );
    receivedAt = _is.ColumnDateTime(
      'receivedAt',
      this,
    );
    rawBarcode = _is.ColumnString(
      'rawBarcode',
      this,
    );
    barcodeFormat = _is.ColumnString(
      'barcodeFormat',
      this,
    );
    gtin = _is.ColumnString(
      'gtin',
      this,
    );
    lotCode = _is.ColumnString(
      'lotCode',
      this,
    );
    lotId = _is.ColumnInt(
      'lotId',
      this,
    );
    productName = _is.ColumnString(
      'productName',
      this,
    );
    barcodeDate = _is.ColumnString(
      'barcodeDate',
      this,
    );
    printedText = _is.ColumnString(
      'printedText',
      this,
    );
    sourceType = _is.ColumnString(
      'sourceType',
      this,
    );
    ocrEngine = _is.ColumnString(
      'ocrEngine',
      this,
    );
    candidates = _is.ColumnSerializable<List<_iyj52big.DateCandidate>>(
      'candidates',
      this,
    );
    candidateDate = _is.ColumnString(
      'candidateDate',
      this,
    );
    candidateKind = _is.ColumnString(
      'candidateKind',
      this,
    );
    candidatePrecision = _is.ColumnString(
      'candidatePrecision',
      this,
    );
    issues = _is.ColumnSerializable<List<String>>(
      'issues',
      this,
    );
    status = _is.ColumnString(
      'status',
      this,
    );
    confirmedDate = _is.ColumnString(
      'confirmedDate',
      this,
    );
    confirmedKind = _is.ColumnString(
      'confirmedKind',
      this,
    );
    confirmedPrecision = _is.ColumnString(
      'confirmedPrecision',
      this,
    );
    reviewedBy = _is.ColumnString(
      'reviewedBy',
      this,
    );
    reviewedAt = _is.ColumnDateTime(
      'reviewedAt',
      this,
    );
    version = _is.ColumnInt(
      'version',
      this,
    );
    cropPath = _is.ColumnString(
      'cropPath',
      this,
    );
    cropMime = _is.ColumnString(
      'cropMime',
      this,
    );
  }

  late final PackageObservationUpdateTable updateTable;

  late final _is.ColumnInt workspaceId;

  /// Generated by the app once per physical package; retries reuse it.
  late final _is.ColumnString packageId;

  late final _is.ColumnString authorId;

  late final _is.ColumnDateTime capturedAt;

  late final _is.ColumnDateTime receivedAt;

  late final _is.ColumnString rawBarcode;

  late final _is.ColumnString barcodeFormat;

  late final _is.ColumnString gtin;

  /// From the barcode only. Null means the batch is unknown.
  late final _is.ColumnString lotCode;

  late final _is.ColumnInt lotId;

  late final _is.ColumnString productName;

  /// Expiry or best-before carried by a GS1 barcode, if any.
  late final _is.ColumnString barcodeDate;

  /// The original recognised or typed text, kept even after review.
  late final _is.ColumnString printedText;

  /// ocr, manual or barcode_only.
  late final _is.ColumnString sourceType;

  late final _is.ColumnString ocrEngine;

  late final _is.ColumnSerializable<List<_iyj52big.DateCandidate>> candidates;

  /// Server's proposal; never approved by itself.
  late final _is.ColumnString candidateDate;

  late final _is.ColumnString candidateKind;

  late final _is.ColumnString candidatePrecision;

  late final _is.ColumnSerializable<List<String>> issues;

  /// pending_review or confirmed.
  late final _is.ColumnString status;

  late final _is.ColumnString confirmedDate;

  late final _is.ColumnString confirmedKind;

  late final _is.ColumnString confirmedPrecision;

  late final _is.ColumnString reviewedBy;

  late final _is.ColumnDateTime reviewedAt;

  /// Increases on every review, so a stale edit is refused.
  late final _is.ColumnInt version;

  /// Private storage path; never a public URL.
  late final _is.ColumnString cropPath;

  late final _is.ColumnString cropMime;

  @override
  List<_is.Column> get columns => [
    id,
    workspaceId,
    packageId,
    authorId,
    capturedAt,
    receivedAt,
    rawBarcode,
    barcodeFormat,
    gtin,
    lotCode,
    lotId,
    productName,
    barcodeDate,
    printedText,
    sourceType,
    ocrEngine,
    candidates,
    candidateDate,
    candidateKind,
    candidatePrecision,
    issues,
    status,
    confirmedDate,
    confirmedKind,
    confirmedPrecision,
    reviewedBy,
    reviewedAt,
    version,
    cropPath,
    cropMime,
  ];
}

class PackageObservationInclude extends _is.IncludeObject {
  PackageObservationInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => PackageObservation.t;
}

class PackageObservationIncludeList extends _is.IncludeList {
  PackageObservationIncludeList._({
    _is.WhereExpressionBuilder<PackageObservationTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(PackageObservation.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => PackageObservation.t;
}

class PackageObservationRepository {
  const PackageObservationRepository._();

  /// Returns a list of [PackageObservation]s matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// ```dart
  /// var persons = await Persons.db.find(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// );
  /// ```
  Future<List<PackageObservation>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PackageObservationTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PackageObservationTable>? orderBy,
    _is.OrderByListBuilder<PackageObservationTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<PackageObservation>(
      where: where?.call(PackageObservation.t),
      orderBy: orderBy?.call(PackageObservation.t),
      orderByList: orderByList?.call(PackageObservation.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [PackageObservation]s matching the given query parameters every time the
  /// source tables are modified.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// Use [throttle] to specify the minimum interval between queries. It can
  /// also be set to `null`, in which case the stream will only be throttled
  /// when its subscription is paused.
  ///
  /// Source tables are collected from the queried table, [where], [orderBy],
  /// [orderByList], and the [include] graph. [alsoTriggerOnTables] is added
  /// to that set. Pass [Table] instances such as `PackageObservation.t`.
  ///
  /// Raw [Expression] SQL is not inspected. Tables referenced only in raw
  /// SQL must be passed via [alsoTriggerOnTables].
  ///
  /// The stream always reads committed state and never joins an ambient
  /// [Transaction]. Emissions for a write fire after that write commits.
  ///
  /// Currently only supported on SQLite. Calling this method on PostgreSQL
  /// throws an [UnsupportedError].
  ///
  /// ```dart
  /// var subscription = Persons.db.watch(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// ).listen((persons) {
  ///   // Handle the latest matching rows.
  /// });
  /// ```
  _ida.Stream<List<PackageObservation>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PackageObservationTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PackageObservationTable>? orderBy,
    _is.OrderByListBuilder<PackageObservationTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<PackageObservation>(
      where: where?.call(PackageObservation.t),
      orderBy: orderBy?.call(PackageObservation.t),
      orderByList: orderByList?.call(PackageObservation.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [PackageObservation] matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// [offset] defines how many items to skip, after which the next one will be picked.
  ///
  /// ```dart
  /// var youngestPerson = await Persons.db.findFirstRow(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.age,
  /// );
  /// ```
  Future<PackageObservation?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PackageObservationTable>? where,
    int? offset,
    _is.OrderByBuilder<PackageObservationTable>? orderBy,
    _is.OrderByListBuilder<PackageObservationTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<PackageObservation>(
      where: where?.call(PackageObservation.t),
      orderBy: orderBy?.call(PackageObservation.t),
      orderByList: orderByList?.call(PackageObservation.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [PackageObservation] by its [id] or null if no such row exists.
  Future<PackageObservation?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<PackageObservation>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [PackageObservation]s in the list and returns the inserted rows.
  ///
  /// The returned [PackageObservation]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  ///
  /// If [noReturn] is set to `true`, the inserted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PackageObservation>> insert(
    _is.DatabaseSession session,
    List<PackageObservation> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<PackageObservation>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [PackageObservation] and returns the inserted row.
  ///
  /// The returned [PackageObservation] will have its `id` field set.
  Future<PackageObservation> insertRow(
    _is.DatabaseSession session,
    PackageObservation row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<PackageObservation>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [PackageObservation]s in the list and returns the resulting rows.
  ///
  /// If a row conflicts on the given [conflictColumns], the existing row is
  /// updated with the new values. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies to rows matching the
  /// given expression. Conflicting rows that don't match are skipped and not
  /// returned, so the resulting list may be shorter than [rows].
  ///
  /// The returned [PackageObservation]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PackageObservation>> upsert(
    _is.DatabaseSession session,
    List<PackageObservation> rows, {
    required _is.ColumnSelections<PackageObservationTable> conflictColumns,
    _is.ColumnSelections<PackageObservationTable>? updateColumns,
    _is.WhereExpressionBuilder<PackageObservationTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<PackageObservation>(
      rows,
      conflictColumns: conflictColumns(PackageObservation.t),
      updateColumns: updateColumns?.call(PackageObservation.t),
      updateWhere: updateWhere?.call(PackageObservation.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [PackageObservation] and returns the resulting row.
  ///
  /// If the row conflicts on the given [conflictColumns], the existing row is
  /// updated. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies when the existing
  /// row matches the expression. Returns `null` if no row was affected — for
  /// example when [updateWhere] does not match the conflicting row.
  ///
  /// The returned [PackageObservation] will have its `id` field set.
  Future<PackageObservation?> upsertRow(
    _is.DatabaseSession session,
    PackageObservation row, {
    required _is.ColumnSelections<PackageObservationTable> conflictColumns,
    _is.ColumnSelections<PackageObservationTable>? updateColumns,
    _is.WhereExpressionBuilder<PackageObservationTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<PackageObservation>(
      row,
      conflictColumns: conflictColumns(PackageObservation.t),
      updateColumns: updateColumns?.call(PackageObservation.t),
      updateWhere: updateWhere?.call(PackageObservation.t),
      transaction: transaction,
    );
  }

  /// Updates all [PackageObservation]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PackageObservation>> update(
    _is.DatabaseSession session,
    List<PackageObservation> rows, {
    _is.ColumnSelections<PackageObservationTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<PackageObservation>(
      rows,
      columns: columns?.call(PackageObservation.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [PackageObservation]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<PackageObservation> updateRow(
    _is.DatabaseSession session,
    PackageObservation row, {
    _is.ColumnSelections<PackageObservationTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<PackageObservation>(
      row,
      columns: columns?.call(PackageObservation.t),
      transaction: transaction,
    );
  }

  /// Updates a single [PackageObservation] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<PackageObservation?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<PackageObservationUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<PackageObservation>(
      id,
      columnValues: columnValues(PackageObservation.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [PackageObservation]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PackageObservation>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<PackageObservationUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<PackageObservationTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PackageObservationTable>? orderBy,
    _is.OrderByListBuilder<PackageObservationTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<PackageObservation>(
      columnValues: columnValues(PackageObservation.t.updateTable),
      where: where(PackageObservation.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(PackageObservation.t),
      orderByList: orderByList?.call(PackageObservation.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [PackageObservation]s in the list and returns the deleted rows.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PackageObservation>> delete(
    _is.DatabaseSession session,
    List<PackageObservation> rows, {
    _is.OrderByBuilder<PackageObservationTable>? orderBy,
    _is.OrderByListBuilder<PackageObservationTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<PackageObservation>(
      rows,
      orderBy: orderBy?.call(PackageObservation.t),
      orderByList: orderByList?.call(PackageObservation.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [PackageObservation].
  Future<PackageObservation> deleteRow(
    _is.DatabaseSession session,
    PackageObservation row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<PackageObservation>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PackageObservation>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<PackageObservationTable> where,
    _is.OrderByBuilder<PackageObservationTable>? orderBy,
    _is.OrderByListBuilder<PackageObservationTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<PackageObservation>(
      where: where(PackageObservation.t),
      orderBy: orderBy?.call(PackageObservation.t),
      orderByList: orderByList?.call(PackageObservation.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PackageObservationTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<PackageObservation>(
      where: where?.call(PackageObservation.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [PackageObservation] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<PackageObservationTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<PackageObservation>(
      where: where(PackageObservation.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
