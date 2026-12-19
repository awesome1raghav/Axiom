import 'package:axiom_server/src/generated/protocol.dart';
import 'package:axiom_server/src/scan/scan_registry.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Scan resolution', (sessions, endpoints) {
    TestSessionBuilder account(String id) => sessions.copyWith(
      authentication: AuthenticationOverride.authenticationInfo(id, {}),
    );
    final owner = account('scan-owner');
    final other = account('scan-other');
    final at = DateTime.utc(2026, 12, 20, 9);
    var serial = 0;
    String id() => 'req-test-${(serial++).toString().padLeft(4, '0')}';

    Future<ScanResolution> scan(
      String raw,
      String format, {
      TestSessionBuilder? as,
      String? requestId,
    }) => endpoints.scan.resolveScan(
      as ?? owner,
      requestId ?? id(),
      raw,
      format,
      at,
    );

    Future<int> stored(String who) async {
      final session = owner.build();
      addTearDown(session.close);
      return ScanObservation.db.count(
        session,
        where: (row) => row.owner.equals(who),
      );
    }

    const lotA = '(01)02001234000017(17)270331(10)DEMO-A1';
    const lotB = '(01)02001234000017(17)270930(10)DEMO-B2';

    test('anonymous callers are refused', () async {
      await expectLater(
        endpoints.scan.resolveScan(sessions, id(), lotA, 'code128', at),
        throwsException,
      );
      await expectLater(
        endpoints.scan.confirmObservation(sessions, 1),
        throwsException,
      );
    });

    test('a repeated request ID replays the stored result', () async {
      final first = await scan(lotA, 'code128', requestId: 'req-dup-0001');
      final again = await scan(lotA, 'code128', requestId: 'req-dup-0001');
      expect(first.replayed, isFalse);
      expect(again.replayed, isTrue);
      expect(again.observationId, first.observationId);
      expect(again.lot?.lotCode, 'DEMO-A1');
      expect(await stored('scan-owner'), 1);
    });

    test('a request ID reused for a different code is refused', () async {
      await scan(lotA, 'code128', requestId: 'req-reuse-01');
      await expectLater(
        scan(lotB, 'code128', requestId: 'req-reuse-01'),
        throwsA(isA<ScanFailure>().having((f) => f.code, 'code', 'conflict')),
      );
      expect(await stored('scan-owner'), 1);
    });

    test('malformed requests are refused before anything is stored', () async {
      for (final call in [
        () => scan(lotA, 'code128', requestId: 'bad id'),
        () => scan('', 'code128'),
        () => scan('x' * 600, 'qr'),
        () => scan(lotA, 'pdf417'),
      ]) {
        await expectLater(
          call(),
          throwsA(isA<ScanFailure>().having((f) => f.code, 'code', 'invalid')),
        );
      }
      expect(await stored('scan-owner'), 0);
    });

    test('an invalid code is kept as evidence but yields nothing', () async {
      final result = await scan('1728010112345', 'ean13');
      expect(result.classification, 'invalid');
      expect(result.checkDigitValid, isFalse);
      expect(result.gtin, isNull);
      expect(result.product, isNull);
      expect(result.issues, isNotEmpty);
      await expectLater(
        endpoints.scan.confirmObservation(owner, result.observationId),
        throwsA(isA<ScanFailure>().having((f) => f.code, 'code', 'invalid')),
      );
    });

    test('an unknown product says so and keeps its leading zeros', () async {
      final result = await scan('036000291452', 'upcA');
      expect(result.classification, 'retail');
      expect(result.gtin, '00036000291452');
      expect(result.product, isNull);
      expect(result.lot, isNull);
      expect(result.expiryDate, isNull);
      expect(
        result.unknown.join(' '),
        allOf(contains('not in the AXIOM registry'), contains('Lot')),
      );
    });

    test('a retail code finds the product but never invents a lot', () async {
      final result = await scan('2001234000017', 'ean13');
      expect(result.product?.gtin, DemoRegistry.productGtin);
      expect(result.product?.isDemo, isTrue);
      expect(result.lot, isNull);
      expect(result.lotCode, isNull);
      expect(result.expiryDate, isNull);
      expect(result.dateStatus, isNull);
      expect(result.otherLots.map((l) => l.lotCode), ['DEMO-A1', 'DEMO-B2']);
      expect(result.unknown.join(' '), contains('never the batch'));
      expect(
        result.evidence.firstWhere((e) => e.field == 'product').source,
        'demo_registry',
      );
    });

    test('one GTIN resolves to two different lots and dates', () async {
      final a = await scan(lotA, 'code128');
      final b = await scan(lotB, 'code128');
      expect(a.product?.id, b.product?.id);
      expect(a.lot?.lotCode, 'DEMO-A1');
      expect(b.lot?.lotCode, 'DEMO-B2');
      expect(a.expiryDate, '2027-03-31');
      expect(b.expiryDate, '2027-09-30');
      expect(a.dateStatus, 'upcoming');
      expect(a.otherLots.single.lotCode, 'DEMO-B2');
      expect(b.otherLots.single.lotCode, 'DEMO-A1');
      expect(
        a.evidence.firstWhere((e) => e.field == 'expiry').source,
        'barcode',
      );
      expect(a.issues, isEmpty);
    });

    test('a code that disagrees with the registry is flagged', () async {
      final result = await scan(
        '(01)02001234000017(17)270401(10)DEMO-A1',
        'code128',
      );
      expect(result.lot?.lotCode, 'DEMO-A1');
      expect(result.expiryDate, '2027-04-01');
      expect(result.issues.single, contains('2027-03-31'));
    });

    test('an unregistered lot of a known product is reported', () async {
      final result = await scan(
        '(01)02001234000017(17)270331(10)OTHER-9',
        'code128',
      );
      expect(result.product, isNotNull);
      expect(result.lot, isNull);
      expect(result.lotCode, 'OTHER-9');
      expect(result.unknown.join(' '), contains('not registered'));
    });

    test('the demo equipment label resolves to its record', () async {
      final result = await scan(DemoRegistry.equipmentLabel, 'qr');
      expect(result.classification, 'equipment');
      expect(result.equipment?.referenceId, 'ref-ta1');
      expect(result.equipment?.isDemo, isTrue);
      final missing = await scan('AXIOM:EQ:NOPE-1', 'qr');
      expect(missing.equipment, isNull);
      expect(missing.unknown.single, contains('not registered'));
    });

    test('confirmation is explicit, owner-only and repeatable', () async {
      final result = await scan(lotA, 'code128');
      expect(result.status, 'pending_review');
      await expectLater(
        endpoints.scan.confirmObservation(other, result.observationId),
        throwsA(isA<ScanFailure>().having((f) => f.code, 'code', 'not_found')),
      );
      final confirmed = await endpoints.scan.confirmObservation(
        owner,
        result.observationId,
      );
      expect(confirmed.status, 'confirmed');
      expect(confirmed.confirmedAt, isNotNull);
      final again = await endpoints.scan.confirmObservation(
        owner,
        result.observationId,
      );
      expect(again.confirmedAt, confirmed.confirmedAt);
    });

    test('request IDs are scoped to their account', () async {
      final mine = await scan(lotA, 'code128', requestId: 'req-shared-01');
      final theirs = await scan(
        lotA,
        'code128',
        as: other,
        requestId: 'req-shared-01',
      );
      expect(theirs.replayed, isFalse);
      expect(theirs.observationId, isNot(mine.observationId));
      // The other account cannot replay or overwrite this account's scan.
      await expectLater(
        scan(lotB, 'code128', as: other, requestId: 'req-shared-01'),
        throwsA(isA<ScanFailure>().having((f) => f.code, 'code', 'conflict')),
      );
      expect(await stored('scan-owner'), 1);
      expect(await stored('scan-other'), 1);
    });
  });
}
