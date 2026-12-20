import 'package:axiom_server/src/endpoints/lots_endpoint.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  test('product numbers are padded to 14 digits or refused', () {
    expect(LotsEndpoint.normalizeGtin('2001234000017'), '02001234000017');
    expect(LotsEndpoint.normalizeGtin('12345'), isNull);
  });

  withServerpod('Lot expiry order', (sessions, endpoints) {
    TestSessionBuilder account(String id) => sessions.copyWith(
      authentication: AuthenticationOverride.authenticationInfo(id, {}),
    );
    final a = account('lots-a');
    final b = account('lots-b');
    final c = account('lots-c');
    final at = DateTime.utc(2026, 12, 20);

    test('nothing scanned or named: says so, invents nothing', () async {
      final answer = await endpoints.lots.expiryOrder(a, null);
      expect(answer.basis, 'none');
      expect(answer.entries, isEmpty);
      expect(answer.statement, contains('No product has been scanned'));
    });

    test('demo lots in date order, from the last scanned product', () async {
      await endpoints.scan.resolveScan(
        a,
        'lots-req-0001',
        '2001234000017',
        'ean13',
        at,
      );
      final answer = await endpoints.lots.expiryOrder(a, null);
      expect(answer.basis, 'last_scan');
      expect(answer.gtin, '02001234000017');
      expect(answer.entries.map((e) => e.lotCode), ['DEMO-A1', 'DEMO-B2']);
      expect(answer.entries.first.source, 'demo_registry');
      expect(
        answer.statement,
        contains('lot DEMO-A1 expires first: 2027-03-31'),
      );
      expect(answer.statement, contains('demo'));
      expect(answer.statement, contains('not known unless you scan'));
    });

    test(
      'member-confirmed package dates join; others\' workspaces do not',
      () async {
        final ws = await endpoints.workspaces.create(a, 'Lots');
        final code = await endpoints.workspaces.createInvite(a, ws.id);
        await endpoints.workspaces.join(b, code.code);
        final p = await endpoints.package.submitDateObservation(
          a,
          ws.id,
          'pkg-lots-0001',
          at,
          '2001234000017',
          'ean13',
          'USE BY 15/01/2027',
          'manual',
          null,
        );
        await endpoints.package.reviewDateObservation(
          a,
          ws.id,
          p.id!,
          p.version,
          'use_by',
          '2027-01-15',
          'day',
        );
        final pending = await endpoints.package.submitDateObservation(
          a,
          ws.id,
          'pkg-lots-0002',
          at,
          '2001234000017',
          'ean13',
          'EXP 01/01/2027',
          'manual',
          null,
        );
        expect(pending.status, 'pending_review');

        final member = await endpoints.lots.expiryOrder(b, '2001234000017');
        expect(member.entries.first.source, 'package_review');
        expect(member.entries.first.date, '2027-01-15');
        expect(member.entries.first.lotCode, isNull);
        expect(
          member.entries.any((e) => e.date == '2027-01-01'),
          isFalse,
          reason: 'unreviewed dates are not used',
        );
        expect(
          member.statement,
          startsWith(
            'For Demo coolant concentrate, 1 L (sample) (demo), a '
            'reviewed package with an unknown lot is to be used first',
          ),
        );

        final outsider = await endpoints.lots.expiryOrder(c, '2001234000017');
        expect(
          outsider.entries.every((e) => e.source != 'package_review'),
          isTrue,
        );
      },
    );

    test('month-only dates make an overlapping order uncertain', () async {
      final ws = await endpoints.workspaces.create(a, 'Months');
      final p = await endpoints.package.submitDateObservation(
        a,
        ws.id,
        'pkg-lots-0003',
        at,
        '2001234000017',
        'ean13',
        'BEST BEFORE 03/2027',
        'manual',
        null,
      );
      await endpoints.package.reviewDateObservation(
        a,
        ws.id,
        p.id!,
        p.version,
        'best_before',
        '2027-03',
        'month',
      );
      final answer = await endpoints.lots.expiryOrder(a, '2001234000017');
      expect(answer.entries.first.precision, 'month');
      expect(answer.issues.join(), contains('uncertain'));
      expect(answer.statement, contains('uncertain'));
    });

    test('unknown or unreadable products are reported plainly', () async {
      final unknown = await endpoints.lots.expiryOrder(a, '036000291452');
      expect(unknown.entries, isEmpty);
      expect(unknown.statement, contains('is unknown'));
      final bad = await endpoints.lots.expiryOrder(a, 'abc');
      expect(bad.statement, contains('not a product number'));
    });
  });
}
