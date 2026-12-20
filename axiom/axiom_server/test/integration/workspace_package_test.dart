import 'dart:async';
import 'dart:typed_data';

import 'package:axiom_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

Matcher fails(String code) =>
    throwsA(isA<WorkspaceFailure>().having((f) => f.code, 'code', code));

final png = ByteData.sublistView(
  Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 1, 2]),
);

void main() {
  withServerpod('Workspace packages', (sessions, endpoints) {
    TestSessionBuilder account(String id) => sessions.copyWith(
      authentication: AuthenticationOverride.authenticationInfo(id, {}),
    );
    final a = account('user-a');
    final b = account('user-b');
    final c = account('user-c');
    final at = DateTime.utc(2026, 12, 20, 10);
    const ean = '2001234000017';

    Future<int> shared() async {
      final ws = await endpoints.workspaces.create(a, 'Stores');
      final invite = await endpoints.workspaces.createInvite(a, ws.id);
      final joined = await endpoints.workspaces.join(b, invite.code);
      expect(joined.memberCount, 2);
      expect(joined.isOwner, isFalse);
      return ws.id;
    }

    Future<PackageObservation> submit(
      TestSessionBuilder who,
      int ws,
      String id,
      String text, {
      String? barcode = ean,
      String format = 'ean13',
    }) => endpoints.package.submitDateObservation(
      who,
      ws,
      id,
      at,
      barcode,
      barcode == null ? null : format,
      text,
      'manual',
      null,
    );

    test('acceptance: two packages, same GTIN, different dates, '
        'both visible to the member, hidden from the outsider', () async {
      final ws = await shared();
      final p1 = await submit(a, ws, 'pkg-one-0001', 'EXP 31/03/2027');
      final p2 = await submit(a, ws, 'pkg-two-0002', 'EXP 30/09/2027');
      expect(p1.gtin, '02001234000017');
      expect(p2.gtin, p1.gtin);
      expect(p1.id, isNot(p2.id));
      expect(p1.lotCode, isNull, reason: 'a retail code carries no batch');
      expect(p1.candidateDate, '2027-03-31');
      expect(p1.status, 'pending_review');

      final r1 = await endpoints.package.reviewDateObservation(
        a,
        ws,
        p1.id!,
        p1.version,
        'expiry',
        '2027-03-31',
        'day',
      );
      await endpoints.package.reviewDateObservation(
        a,
        ws,
        p2.id!,
        p2.version,
        'expiry',
        '2027-09-30',
        'day',
      );
      expect(r1.status, 'confirmed');
      expect(r1.printedText, 'EXP 31/03/2027');

      final seen = await endpoints.package.list(b, ws);
      expect(seen.map((p) => p.confirmedDate).toSet(), {
        '2027-03-31',
        '2027-09-30',
      });

      await expectLater(endpoints.package.list(c, ws), fails('not_found'));
      await expectLater(
        endpoints.package.reviewDateObservation(
          c,
          ws,
          p1.id!,
          r1.version,
          'expiry',
          '2027-03-31',
          'day',
        ),
        fails('not_found'),
      );
      await expectLater(
        submit(c, ws, 'pkg-three-003', 'EXP 01/01/2028'),
        fails('not_found'),
      );
    });

    test('a retry after a lost response returns the same package', () async {
      final ws = await shared();
      final first = await submit(a, ws, 'pkg-retry-001', 'EXP 31/03/2027');
      final again = await submit(a, ws, 'pkg-retry-001', 'EXP 31/03/2027');
      expect(again.id, first.id);
      expect((await endpoints.package.list(a, ws)), hasLength(1));
      await expectLater(
        submit(a, ws, 'pkg-retry-001', 'EXP 01/01/2028'),
        fails('conflict'),
      );
      await expectLater(
        submit(b, ws, 'pkg-retry-001', 'EXP 31/03/2027'),
        fails('conflict'),
      );
    });

    test(
      'duplicate confirmation is harmless; a stale edit is refused',
      () async {
        final ws = await shared();
        final p = await submit(a, ws, 'pkg-stale-001', 'EXP 31/03/2027');
        final once = await endpoints.package.reviewDateObservation(
          a,
          ws,
          p.id!,
          1,
          'expiry',
          '2027-03-31',
          'day',
        );
        final twice = await endpoints.package.reviewDateObservation(
          a,
          ws,
          p.id!,
          1,
          'expiry',
          '2027-03-31',
          'day',
        );
        expect(twice.version, once.version);
        await expectLater(
          endpoints.package.reviewDateObservation(
            b,
            ws,
            p.id!,
            1,
            'expiry',
            '2027-04-30',
            'day',
          ),
          fails('conflict'),
        );
        final corrected = await endpoints.package.reviewDateObservation(
          b,
          ws,
          p.id!,
          once.version,
          'best_before',
          '2027-04',
          'month',
        );
        expect(corrected.confirmedPrecision, 'month');
        expect(corrected.printedText, 'EXP 31/03/2027');
        expect(corrected.candidateDate, '2027-03-31');
      },
    );

    test(
      'ambiguous, partial and invalid dates are never made precise',
      () async {
        final ws = await shared();
        final amb = await submit(a, ws, 'pkg-amb-0001', 'USE BY 03/04/2027');
        expect(amb.candidateDate, isNull);
        expect(amb.issues.join(), contains('ambiguous'));
        final part = await submit(a, ws, 'pkg-part-001', 'BEST BEFORE 04/2027');
        expect(part.candidateDate, '2027-04');
        expect(part.candidatePrecision, 'month');
        final none = await submit(a, ws, 'pkg-none-001', 'LOT 12 BATCH');
        expect(none.candidateDate, isNull);
        expect(none.issues.join(), contains('No date'));
        await expectLater(
          endpoints.package.reviewDateObservation(
            a,
            ws,
            amb.id!,
            1,
            'expiry',
            '2027-02-29',
            'day',
          ),
          fails('invalid'),
        );
        await expectLater(
          endpoints.package.reviewDateObservation(
            a,
            ws,
            amb.id!,
            1,
            'unknown',
            '2027-04-03',
            'day',
          ),
          fails('invalid'),
        );
      },
    );

    test(
      'conflicting barcode, registry and printed dates are all kept',
      () async {
        final ws = await shared();
        final p = await submit(
          a,
          ws,
          'pkg-conf-001',
          'EXP 15/03/2027',
          barcode: '(01)02001234000017(17)270331(10)DEMO-A1',
          format: 'code128',
        );
        expect(p.lotCode, 'DEMO-A1');
        expect(p.lotId, isNotNull);
        expect(p.barcodeDate, '2027-03-31');
        expect(p.candidateDate, '2027-03-15');
        expect(
          p.issues.where((i) => i.contains('Both are kept')),
          hasLength(2),
        );
      },
    );

    test(
      'private crops: author uploads, members read, others denied',
      () async {
        final ws = await shared();
        final p = await submit(a, ws, 'pkg-crop-001', 'EXP 31/03/2027');
        await expectLater(
          endpoints.package.uploadCrop(b, ws, p.id!, png),
          fails('forbidden'),
        );
        await expectLater(
          endpoints.package.uploadCrop(
            a,
            ws,
            p.id!,
            ByteData.sublistView(Uint8List.fromList([1, 2, 3])),
          ),
          fails('invalid'),
        );
        final withCrop = await endpoints.package.uploadCrop(a, ws, p.id!, png);
        expect(withCrop.cropPath, startsWith('workspace/$ws/'));
        expect(withCrop.cropMime, 'image/png');
        final read = await endpoints.package.readCrop(b, ws, p.id!);
        expect(read!.lengthInBytes, png.lengthInBytes);
        await expectLater(
          endpoints.package.readCrop(c, ws, p.id!),
          fails('not_found'),
        );
      },
    );

    test('invites: owner only, single use; members can be removed', () async {
      final ws = await shared();
      await expectLater(
        endpoints.workspaces.createInvite(b, ws),
        fails('forbidden'),
      );
      final code = await endpoints.workspaces.createInvite(a, ws);
      await endpoints.workspaces.join(c, code.code);
      await expectLater(
        endpoints.workspaces.join(account('user-d'), code.code),
        fails('invalid'),
      );
      await endpoints.workspaces.removeMember(a, ws, 'user-c');
      await expectLater(endpoints.package.list(c, ws), fails('not_found'));
      expect((await endpoints.workspaces.mine(c)), isEmpty);
      expect((await endpoints.workspaces.mine(b)).single.id, ws);
    });

    test('the stream is member-only and delivers written packages', () async {
      final ws = await shared();
      final outsider = endpoints.package.watch(c, ws);
      await expectLater(outsider.first, fails('not_found'));

      final events = <WorkspaceEvent>[];
      final sub = endpoints.package.watch(b, ws).listen(events.add);
      addTearDown(sub.cancel);
      await Future<void>.delayed(const Duration(milliseconds: 200));
      final p = await submit(a, ws, 'pkg-live-001', 'EXP 31/03/2027');
      await Future<void>.delayed(const Duration(milliseconds: 300));
      expect(events.map((e) => e.observation?.id), contains(p.id));
    });

    test('personal scans stay private and unchanged', () async {
      final ws = await shared();
      await submit(a, ws, 'pkg-priv-001', 'EXP 31/03/2027');
      final scan = await endpoints.scan.resolveScan(
        a,
        'req-private-01',
        ean,
        'ean13',
        at,
      );
      await expectLater(
        endpoints.scan.confirmObservation(b, scan.observationId),
        throwsA(isA<ScanFailure>()),
      );
    });
  });
}
