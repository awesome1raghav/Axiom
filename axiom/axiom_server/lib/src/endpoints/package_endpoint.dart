import 'dart:math';
import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../scan/printed_date.dart';
import '../scan/scan_registry.dart';
import '../scan/scan_rules.dart';
import 'workspaces_endpoint.dart';

/// Physical packages and their printed-date evidence inside a workspace.
///
/// Every call checks membership on the server. A package is identified by
/// the ID the app generated for it, so a retry after a lost response
/// returns the stored record instead of a second package. Nothing here is
/// confirmed except by [reviewDateObservation], an explicit user action;
/// recognition confidence never approves a date.
class PackageEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  static final _packageId = RegExp(r'^[A-Za-z0-9-]{8,64}$');
  static const _maxText = 2000;
  static const _maxCrop = 2 * 1024 * 1024;
  static const _maxPerWorkspace = 5000;
  static const _sources = {'ocr', 'manual', 'barcode_only'};
  static const _storage = 'private';

  Future<PackageObservation> submitDateObservation(
    Session session,
    int workspaceId,
    String packageId,
    DateTime capturedAt,
    String? rawBarcode,
    String? barcodeFormat,
    String? printedText,
    String sourceType,
    String? ocrEngine,
  ) async {
    final member = await WorkspaceAccess.member(session, workspaceId);
    final text = printedText?.trim();
    if (!_packageId.hasMatch(packageId) ||
        !_sources.contains(sourceType) ||
        (text != null && text.length > _maxText) ||
        (rawBarcode != null && rawBarcode.length > 512) ||
        (ocrEngine != null && ocrEngine.length > 80)) {
      throw WorkspaceFailure(code: 'invalid', message: 'Invalid package.');
    }
    if (sourceType != 'barcode_only' && (text == null || text.isEmpty)) {
      throw WorkspaceFailure(
        code: 'invalid',
        message: 'Printed text is required unless only the barcode is kept.',
      );
    }

    final existing = await _byPackage(session, workspaceId, packageId);
    if (existing != null) {
      return _replay(existing, member, rawBarcode, text, sourceType);
    }
    final count = await PackageObservation.db.count(
      session,
      where: (row) => row.workspaceId.equals(workspaceId),
    );
    if (count >= _maxPerWorkspace) {
      throw WorkspaceFailure(code: 'limit', message: 'Workspace is full.');
    }

    final now = DateTime.now().toUtc();
    final issues = <String>[];
    String? gtin, lotCode, productName, barcodeDate;
    int? lotId;
    ProductLot? lot;
    if (rawBarcode != null && rawBarcode.isNotEmpty) {
      final format = formatNamed(barcodeFormat ?? '');
      if (format == null) {
        throw WorkspaceFailure(code: 'invalid', message: 'Unknown format.');
      }
      final reading = readScan(rawBarcode, format, now: now);
      issues.addAll(reading.issues);
      if (reading.usable) {
        await DemoRegistry.ensure(session);
        gtin = reading.gtin;
        lotCode = reading.lotCode;
        barcodeDate = reading.expiry ?? reading.bestBefore;
        if (gtin != null) {
          final product = await ScanProduct.db.findFirstRow(
            session,
            where: (row) => row.gtin.equals(gtin),
          );
          productName = product?.name;
          if (lotCode != null) {
            lot = await ProductLot.db.findFirstRow(
              session,
              where: (row) =>
                  row.gtin.equals(gtin) & row.lotCode.equals(lotCode),
            );
            lotId = lot?.id;
          }
        }
      }
    }

    final candidates = text == null
        ? <DateCandidate>[]
        : readPrintedDates(text);
    final proposed = proposal(candidates);
    if (text != null && candidates.isEmpty) {
      issues.add('No date could be read from the printed text.');
    }
    for (final c in candidates.where((c) => c.value == null)) {
      issues.add('"${c.text}" is ambiguous: ${c.alternatives.join(' or ')}.');
    }
    if (proposed?.value != null && barcodeDate != null) {
      if (!barcodeDate.startsWith(proposed!.value!)) {
        issues.add(
          'The barcode says $barcodeDate; the printed text says '
          '${proposed.value}. Both are kept.',
        );
      }
    }
    final registered = lot?.expiryDate ?? lot?.bestBeforeDate;
    if (proposed?.value != null && registered != null) {
      if (!registered.startsWith(proposed!.value!)) {
        issues.add(
          'The registry has $registered for lot ${lot!.lotCode}; the printed '
          'text says ${proposed.value}. Both are kept.',
        );
      }
    }

    final row = PackageObservation(
      workspaceId: workspaceId,
      packageId: packageId,
      authorId: member.userId,
      capturedAt: capturedAt.toUtc(),
      receivedAt: now,
      rawBarcode: rawBarcode,
      barcodeFormat: barcodeFormat,
      gtin: gtin,
      lotCode: lotCode,
      lotId: lotId,
      productName: productName,
      barcodeDate: barcodeDate,
      printedText: text,
      sourceType: sourceType,
      ocrEngine: ocrEngine,
      candidates: candidates,
      candidateDate: proposed?.value,
      candidateKind: proposed?.kind,
      candidatePrecision: proposed?.precision,
      issues: issues,
      status: 'pending_review',
      version: 1,
    );
    final PackageObservation stored;
    try {
      stored = await PackageObservation.db.insertRow(session, row);
    } on DatabaseUniqueViolationException {
      final winner = await _byPackage(session, workspaceId, packageId);
      if (winner == null) rethrow;
      return _replay(winner, member, rawBarcode, text, sourceType);
    }
    await _announce(session, stored);
    return stored;
  }

  /// The only way a date becomes confirmed. [expectedVersion] must match,
  /// so an edit made from an outdated screen is refused. Repeating the same
  /// review is harmless. The original text and candidates are never
  /// changed, and no product-wide or lot-wide date is touched.
  Future<PackageObservation> reviewDateObservation(
    Session session,
    int workspaceId,
    int observationId,
    int expectedVersion,
    String dateKind,
    String date,
    String precision,
  ) async {
    await WorkspaceAccess.member(session, workspaceId);
    if (!dateKinds.contains(dateKind) ||
        dateKind == 'unknown' ||
        !validReviewedDate(date, precision)) {
      throw WorkspaceFailure(
        code: 'invalid',
        message: 'Choose a date kind and a real date in the stated precision.',
      );
    }
    return session.db
        .transaction((tx) async {
          final row = await _owned(session, workspaceId, observationId, tx: tx);
          if (row.status == 'confirmed' &&
              row.confirmedDate == date &&
              row.confirmedKind == dateKind &&
              row.confirmedPrecision == precision) {
            return row;
          }
          if (row.version != expectedVersion) {
            throw WorkspaceFailure(
              code: 'conflict',
              message: 'Someone changed this package. Reload and review again.',
            );
          }
          row
            ..status = 'confirmed'
            ..confirmedDate = date
            ..confirmedKind = dateKind
            ..confirmedPrecision = precision
            ..reviewedBy = WorkspaceAccess.user(session)
            ..reviewedAt = DateTime.now().toUtc()
            ..version = row.version + 1;
          final updated = await PackageObservation.db.updateRow(
            session,
            row,
            transaction: tx,
          );
          return updated;
        })
        .then((updated) async {
          await _announce(session, updated);
          return updated;
        });
  }

  /// Stores the close-up in private storage. Only its author may attach it,
  /// once; members read it through [readCrop].
  Future<PackageObservation> uploadCrop(
    Session session,
    int workspaceId,
    int observationId,
    ByteData image,
  ) async {
    final member = await WorkspaceAccess.member(session, workspaceId);
    return session.db
        .transaction((tx) async {
          final row = await _owned(session, workspaceId, observationId, tx: tx);
          if (row.authorId != member.userId) {
            throw WorkspaceFailure(
              code: 'forbidden',
              message: 'Only the author can attach the photo.',
            );
          }
          if (row.cropPath != null) return row;
          final bytes = image.buffer.asUint8List(
            image.offsetInBytes,
            image.lengthInBytes,
          );
          final mime = _sniff(bytes);
          if (bytes.isEmpty || bytes.length > _maxCrop || mime == null) {
            throw WorkspaceFailure(
              code: 'invalid',
              message: 'The photo must be a JPEG, PNG or WebP under 2 MB.',
            );
          }
          final random = Random.secure().nextInt(1 << 32).toRadixString(16);
          final path =
              'workspace/$workspaceId/package/${row.id}-$random.${mime.split('/').last}';
          try {
            await session.storage.storeFile(
              storageId: _storage,
              path: path,
              byteData: image,
            );
          } catch (_) {
            throw WorkspaceFailure(
              code: 'storage',
              message: 'The photo could not be stored. Nothing was attached.',
            );
          }
          row
            ..cropPath = path
            ..cropMime = mime;
          return PackageObservation.db.updateRow(session, row, transaction: tx);
        })
        .then((updated) async {
          await _announce(session, updated);
          return updated;
        });
  }

  Future<ByteData?> readCrop(
    Session session,
    int workspaceId,
    int observationId,
  ) async {
    await WorkspaceAccess.member(session, workspaceId);
    final row = await _owned(session, workspaceId, observationId);
    final path = row.cropPath;
    if (path == null) return null;
    return session.storage.retrieveFile(storageId: _storage, path: path);
  }

  Future<List<PackageObservation>> list(
    Session session,
    int workspaceId,
  ) async {
    await WorkspaceAccess.member(session, workspaceId);
    return PackageObservation.db.find(
      session,
      where: (row) => row.workspaceId.equals(workspaceId),
      orderByList: (row) => [row.capturedAt.desc(), row.id.desc()],
      limit: 200,
    );
  }

  /// Live changes for members. Membership is checked on subscribe and again
  /// before every event; a removed member receives `revoked` and the stream
  /// ends.
  Stream<WorkspaceEvent> watch(Session session, int workspaceId) async* {
    final member = await WorkspaceAccess.member(session, workspaceId);
    final events = session.messages.createStream<WorkspaceEvent>(
      WorkspaceAccess.channel(workspaceId),
    );
    await for (final event in events) {
      final still = await WorkspaceAccess.memberOrNull(
        session,
        workspaceId,
        member.userId,
      );
      if (still == null) {
        yield WorkspaceEvent(workspaceId: workspaceId, kind: 'revoked');
        return;
      }
      if (event.kind == 'package') yield event;
    }
  }

  Future<PackageObservation?> _byPackage(
    Session session,
    int workspaceId,
    String packageId,
  ) => PackageObservation.db.findFirstRow(
    session,
    where: (row) =>
        row.workspaceId.equals(workspaceId) & row.packageId.equals(packageId),
  );

  Future<PackageObservation> _owned(
    Session session,
    int workspaceId,
    int observationId, {
    Transaction? tx,
  }) async {
    final row = await PackageObservation.db.findFirstRow(
      session,
      where: (r) =>
          r.id.equals(observationId) & r.workspaceId.equals(workspaceId),
      transaction: tx,
      lockMode: tx == null ? null : LockMode.forUpdate,
    );
    if (row == null) {
      throw WorkspaceFailure(code: 'not_found', message: 'No such package.');
    }
    return row;
  }

  PackageObservation _replay(
    PackageObservation stored,
    WorkspaceMember member,
    String? rawBarcode,
    String? text,
    String sourceType,
  ) {
    if (stored.authorId != member.userId ||
        stored.rawBarcode != rawBarcode ||
        stored.printedText != text ||
        stored.sourceType != sourceType) {
      throw WorkspaceFailure(
        code: 'conflict',
        message: 'This package ID was already used for different evidence.',
      );
    }
    return stored;
  }

  Future<void> _announce(Session session, PackageObservation row) =>
      session.messages.postMessage(
        WorkspaceAccess.channel(row.workspaceId),
        WorkspaceEvent(
          workspaceId: row.workspaceId,
          kind: 'package',
          observation: row,
        ),
      );

  static String? _sniff(Uint8List b) {
    if (b.length > 3 && b[0] == 0xFF && b[1] == 0xD8 && b[2] == 0xFF) {
      return 'image/jpeg';
    }
    if (b.length > 8 &&
        b[0] == 0x89 &&
        b[1] == 0x50 &&
        b[2] == 0x4E &&
        b[3] == 0x47) {
      return 'image/png';
    }
    if (b.length > 12 &&
        String.fromCharCodes(b.sublist(0, 4)) == 'RIFF' &&
        String.fromCharCodes(b.sublist(8, 12)) == 'WEBP') {
      return 'image/webp';
    }
    return null;
  }
}
