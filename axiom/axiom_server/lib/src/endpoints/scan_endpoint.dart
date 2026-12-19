import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../scan/scan_registry.dart';
import '../scan/scan_rules.dart';

/// Resolves scanned codes against AXIOM's registry and keeps each scan as an
/// observation owned by the account that sent it.
///
/// The server re-reads every payload itself; nothing the app decided about a
/// code is trusted. Each request carries an ID the app generated for that
/// physical scan, so a retry after a dropped connection returns the stored
/// result instead of recording the scan twice.
class ScanEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  static const _maxPayload = 512;
  static const _maxObservations = 2000;
  static final _requestId = RegExp(r'^[A-Za-z0-9-]{8,64}$');

  Future<ScanResolution> resolveScan(
    Session session,
    String requestId,
    String rawPayload,
    String format,
    DateTime scannedAt,
  ) async {
    final owner = session.authenticated!.userIdentifier;
    final codeFormat = formatNamed(format);
    if (!_requestId.hasMatch(requestId)) {
      throw ScanFailure(code: 'invalid', message: 'Malformed request ID.');
    }
    if (rawPayload.isEmpty || rawPayload.length > _maxPayload) {
      throw ScanFailure(code: 'invalid', message: 'Empty or oversized code.');
    }
    if (codeFormat == null) {
      throw ScanFailure(code: 'invalid', message: 'Unknown barcode format.');
    }

    final existing = await _find(session, owner, requestId);
    if (existing != null) return _replay(session, existing, rawPayload, format);

    await DemoRegistry.ensure(session);

    final receivedAt = DateTime.now().toUtc();
    final reading = readScan(rawPayload, codeFormat, now: receivedAt);
    final product = reading.gtin == null
        ? null
        : await ScanProduct.db.findFirstRow(
            session,
            where: (row) => row.gtin.equals(reading.gtin),
          );
    final lot = reading.gtin == null || reading.lotCode == null
        ? null
        : await ProductLot.db.findFirstRow(
            session,
            where: (row) =>
                row.gtin.equals(reading.gtin) &
                row.lotCode.equals(reading.lotCode),
          );
    final equipment = reading.equipmentLabel == null
        ? null
        : await EquipmentRecord.db.findFirstRow(
            session,
            where: (row) => row.labelCode.equals(reading.equipmentLabel),
          );

    final count = await ScanObservation.db.count(
      session,
      where: (row) => row.owner.equals(owner),
    );
    if (count >= _maxObservations) {
      throw ScanFailure(
        code: 'limit',
        message: 'This account has reached its scan limit.',
      );
    }

    final ScanObservation stored;
    try {
      stored = await ScanObservation.db.insertRow(
        session,
        ScanObservation(
          owner: owner,
          requestId: requestId,
          rawPayload: rawPayload,
          format: format,
          classification: reading.classification,
          gtin: reading.gtin,
          lotCode: reading.lotCode,
          expiryDate: reading.expiry,
          bestBeforeDate: reading.bestBefore,
          productId: product?.id,
          lotId: lot?.id,
          equipmentId: equipment?.id,
          status: 'pending_review',
          scannedAt: scannedAt.toUtc(),
          receivedAt: receivedAt,
        ),
      );
    } on DatabaseUniqueViolationException {
      // The same request arrived twice at once; the other copy won.
      final winner = await _find(session, owner, requestId);
      if (winner == null) rethrow;
      return _replay(session, winner, rawPayload, format);
    }
    return _resolution(session, stored, replayed: false);
  }

  /// Marks an observation as confirmed by the user. Only ever called from an
  /// explicit user action in the app; codes that failed validation cannot be
  /// confirmed.
  Future<ScanResolution> confirmObservation(
    Session session,
    int observationId,
  ) async {
    final owner = session.authenticated!.userIdentifier;
    final observation = await ScanObservation.db.findFirstRow(
      session,
      where: (row) => row.id.equals(observationId) & row.owner.equals(owner),
    );
    if (observation == null) {
      throw ScanFailure(code: 'not_found', message: 'No such scan.');
    }
    if (observation.classification == 'invalid') {
      throw ScanFailure(
        code: 'invalid',
        message: 'A code that failed validation cannot be confirmed.',
      );
    }
    if (observation.status != 'confirmed') {
      observation
        ..status = 'confirmed'
        ..confirmedAt = DateTime.now().toUtc();
      await ScanObservation.db.updateRow(session, observation);
    }
    return _resolution(session, observation, replayed: false);
  }

  Future<ScanObservation?> _find(
    Session session,
    String owner,
    String requestId,
  ) => ScanObservation.db.findFirstRow(
    session,
    where: (row) => row.owner.equals(owner) & row.requestId.equals(requestId),
  );

  Future<ScanResolution> _replay(
    Session session,
    ScanObservation stored,
    String rawPayload,
    String format,
  ) {
    if (stored.rawPayload != rawPayload || stored.format != format) {
      throw ScanFailure(
        code: 'conflict',
        message: 'This request ID was already used for a different code.',
      );
    }
    return _resolution(session, stored, replayed: true);
  }

  /// Rebuilds the result from the stored observation, so a replay reports
  /// exactly what was decided when the scan first arrived.
  Future<ScanResolution> _resolution(
    Session session,
    ScanObservation stored, {
    required bool replayed,
  }) async {
    final reading = readScan(
      stored.rawPayload,
      formatNamed(stored.format)!,
      now: stored.receivedAt,
    );
    final product = stored.productId == null
        ? null
        : await ScanProduct.db.findById(session, stored.productId!);
    final lot = stored.lotId == null
        ? null
        : await ProductLot.db.findById(session, stored.lotId!);
    final equipment = stored.equipmentId == null
        ? null
        : await EquipmentRecord.db.findById(session, stored.equipmentId!);
    final otherLots = product == null
        ? <ProductLot>[]
        : (await ProductLot.db.find(
            session,
            where: (row) => row.gtin.equals(product.gtin),
            orderBy: (row) => row.lotCode,
          )).where((other) => other.id != lot?.id).toList();

    final evidence = <ScanEvidence>[];
    final unknown = <String>[];
    final issues = List<String>.of(reading.issues);
    final symbology = reading.format.label;
    String registrySource(bool demo) => demo ? 'demo_registry' : 'registry';

    switch (stored.classification) {
      case 'invalid':
        unknown.add(
          'Everything: this code failed validation, so nothing in it is used.',
        );
      case 'retail' || 'gs1':
        if (stored.gtin == null) {
          unknown.add(
            'Product number: ${reading.format.label} codes are not expanded '
            'to a GTIN yet.',
          );
        } else {
          evidence.add(
            ScanEvidence(
              field: 'gtin',
              value: stored.gtin!,
              source: 'barcode',
              detail: 'Decoded from the $symbology code; check digit verified.',
            ),
          );
        }
        if (stored.lotCode != null) {
          evidence.add(
            ScanEvidence(
              field: 'lot',
              value: stored.lotCode!,
              source: 'barcode',
              detail: 'GS1 field (10), read from the code.',
            ),
          );
        } else {
          unknown.add(
            stored.classification == 'retail'
                ? 'Lot: a retail barcode identifies the product, never the '
                      'batch.'
                : 'Lot: this GS1 code carries no batch field.',
          );
        }
        if (stored.expiryDate != null) {
          evidence.add(
            ScanEvidence(
              field: 'expiry',
              value: stored.expiryDate!,
              source: 'barcode',
              detail: 'GS1 field (17), read from the code and checked.',
            ),
          );
        }
        if (stored.bestBeforeDate != null) {
          evidence.add(
            ScanEvidence(
              field: 'best_before',
              value: stored.bestBeforeDate!,
              source: 'barcode',
              detail: 'GS1 field (15), read from the code and checked.',
            ),
          );
        }
        if (stored.expiryDate == null && stored.bestBeforeDate == null) {
          unknown.add(
            stored.classification == 'retail'
                ? 'Expiry: a retail barcode carries no date. Read the date '
                      'printed on the pack.'
                : 'Expiry: this GS1 code carries no date field.',
          );
        }
        if (product != null) {
          evidence.add(
            ScanEvidence(
              field: 'product',
              value: product.name,
              source: registrySource(product.isDemo),
              detail: product.source,
            ),
          );
        } else if (stored.gtin != null) {
          unknown.add(
            'Product: GTIN ${stored.gtin} is not in the AXIOM registry.',
          );
        }
        if (lot != null) {
          final registered = lot.expiryDate;
          evidence.add(
            ScanEvidence(
              field: 'registered_lot',
              value: registered == null
                  ? lot.lotCode
                  : '${lot.lotCode}, registered expiry $registered',
              source: registrySource(lot.isDemo),
              detail: lot.source,
            ),
          );
          if (registered != null &&
              stored.expiryDate != null &&
              registered != stored.expiryDate) {
            issues.add(
              'The code says expiry ${stored.expiryDate}; the registry has '
              '$registered for lot ${lot.lotCode}. Check the printed date.',
            );
          }
        } else if (stored.lotCode != null && product != null) {
          unknown.add(
            'Registered lot: ${stored.lotCode} is not registered for this '
            'product.',
          );
        }
      case 'equipment':
        if (equipment != null) {
          evidence.add(
            ScanEvidence(
              field: 'equipment',
              value: equipment.name,
              source: registrySource(equipment.isDemo),
              detail: equipment.source,
            ),
          );
        } else {
          unknown.add(
            'Equipment: label ${stored.rawPayload} is not registered.',
          );
        }
      default:
        unknown.add(
          'Identity: this code is not a product number, a GS1 code or an '
          'AXIOM equipment label.',
        );
    }

    final useBy = stored.expiryDate ?? stored.bestBeforeDate;
    return ScanResolution(
      requestId: stored.requestId,
      observationId: stored.id!,
      replayed: replayed,
      status: stored.status,
      classification: stored.classification,
      format: stored.format,
      rawPayload: stored.rawPayload,
      checkDigitValid: reading.checkDigitValid,
      issues: issues,
      gtin: stored.gtin,
      lotCode: stored.lotCode,
      expiryDate: stored.expiryDate,
      bestBeforeDate: stored.bestBeforeDate,
      dateStatus: dateStatus(useBy, stored.receivedAt),
      product: product,
      lot: lot,
      otherLots: otherLots,
      equipment: equipment,
      evidence: evidence,
      unknown: unknown,
      scannedAt: stored.scannedAt,
      receivedAt: stored.receivedAt,
      confirmedAt: stored.confirmedAt,
    );
  }
}
