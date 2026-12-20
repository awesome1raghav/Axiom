import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../scan/scan_registry.dart';

/// Answers "which lot expires first?" from stored records only: registry
/// lots for the product, plus package dates a member of one of the
/// caller's workspaces reviewed and confirmed. Nothing is estimated.
class LotsEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  static const _useKinds = {'expiry', 'use_by', 'best_before'};

  Future<LotExpiryAnswer> expiryOrder(Session session, String? gtin) async {
    final owner = session.authenticated!.userIdentifier;
    await DemoRegistry.ensure(session);

    var basis = 'requested';
    String? code;
    if (gtin != null && gtin.trim().isNotEmpty) {
      code = normalizeGtin(gtin);
      if (code == null) {
        return _none(
          'requested',
          '"$gtin" is not a product number AXIOM can read.',
        );
      }
    } else {
      basis = 'last_scan';
      final last = await ScanObservation.db.findFirstRow(
        session,
        where: (row) => row.owner.equals(owner) & row.gtin.notEquals(null),
        orderByList: (row) => [row.receivedAt.desc()],
      );
      code = last?.gtin;
      if (code == null) {
        return _none(
          'none',
          'No product has been scanned or named yet, so there are no lots to '
              'compare. Scan the product first.',
        );
      }
    }

    final product = await ScanProduct.db.findFirstRow(
      session,
      where: (row) => row.gtin.equals(code),
    );
    final entries = <LotExpiryEntry>[];
    final issues = <String>[];

    final lots = await ProductLot.db.find(
      session,
      where: (row) => row.gtin.equals(code),
    );
    for (final lot in lots) {
      final date = lot.expiryDate ?? lot.bestBeforeDate;
      if (date == null) {
        issues.add('Lot ${lot.lotCode} has no recorded date.');
        continue;
      }
      entries.add(
        LotExpiryEntry(
          lotCode: lot.lotCode,
          date: date,
          precision: 'day',
          kind: lot.expiryDate != null ? 'expiry' : 'best_before',
          source: lot.isDemo ? 'demo_registry' : 'registry',
          detail: lot.isDemo
              ? 'Registered lot (demo data).'
              : 'Registered lot (${lot.source}).',
        ),
      );
    }

    final memberships = await WorkspaceMember.db.find(
      session,
      where: (row) => row.userId.equals(owner),
    );
    final workspaceIds = memberships.map((m) => m.workspaceId).toSet();
    if (workspaceIds.isNotEmpty) {
      final reviewed = await PackageObservation.db.find(
        session,
        where: (row) =>
            row.gtin.equals(code) &
            row.status.equals('confirmed') &
            row.workspaceId.inSet(workspaceIds),
      );
      for (final p in reviewed) {
        if (!_useKinds.contains(p.confirmedKind)) continue;
        entries.add(
          LotExpiryEntry(
            lotCode: p.lotCode,
            date: p.confirmedDate!,
            precision: p.confirmedPrecision ?? 'day',
            kind: p.confirmedKind!,
            source: 'package_review',
            detail:
                'One package, date confirmed by a workspace member on '
                '${p.reviewedAt?.toIso8601String().substring(0, 10)}.',
          ),
        );
      }
    }

    entries.sort((a, b) {
      final byDate = _start(a).compareTo(_start(b));
      return byDate != 0
          ? byDate
          : (a.lotCode ?? '~').compareTo(b.lotCode ?? '~');
    });

    final name = product == null
        ? 'product $code'
        : '${product.name}${product.isDemo ? ' (demo)' : ''}';
    if (entries.isEmpty) {
      return LotExpiryAnswer(
        gtin: code,
        productName: product?.name,
        isDemoProduct: product?.isDemo ?? false,
        basis: basis,
        entries: const [],
        issues: issues,
        statement:
            'No dated lot or reviewed package is stored for $name, so which '
            'one expires first is unknown.',
      );
    }

    final first = entries.first;
    if (entries.length > 1 && _overlap(first, entries[1])) {
      issues.add(
        '${_label(first)} and ${_label(entries[1])} fall in the same month '
        'and at least one has no day, so their order is uncertain.',
      );
    }
    final rest = entries.skip(1).take(3).map((e) => '${_label(e)} ${_when(e)}');
    final statement = StringBuffer(
      'For $name, ${_label(first)} ${_kindVerb(first)} first: ${_when(first)}'
      ' (${_sourceWord(first)}).',
    );
    if (rest.isNotEmpty) statement.write(' Then ${rest.join('; ')}.');
    if (issues.any((i) => i.contains('uncertain'))) {
      statement.write(' The order of the first two is uncertain.');
    }
    statement.write(
      ' These are stored records; which lots you actually hold is not known '
      'unless you scan or review them.',
    );

    return LotExpiryAnswer(
      gtin: code,
      productName: product?.name,
      isDemoProduct: product?.isDemo ?? false,
      basis: basis,
      entries: entries,
      issues: issues,
      statement: statement.toString(),
    );
  }

  static LotExpiryAnswer _none(String basis, String statement) =>
      LotExpiryAnswer(
        basis: basis,
        isDemoProduct: false,
        entries: const [],
        issues: const [],
        statement: statement,
      );

  /// Retail and GTIN-14 numbers, padded to 14 digits. Null when unusable.
  static String? normalizeGtin(String raw) {
    final digits = raw.replaceAll(RegExp(r'[\s-]'), '');
    if (!RegExp(r'^\d{8}$|^\d{12,14}$').hasMatch(digits)) return null;
    return digits.padLeft(14, '0');
  }

  static String _start(LotExpiryEntry e) =>
      e.precision == 'month' ? '${e.date}-01' : e.date;

  static bool _overlap(LotExpiryEntry a, LotExpiryEntry b) =>
      (a.precision == 'month' || b.precision == 'month') &&
      a.date.substring(0, 7) == b.date.substring(0, 7);

  static String _label(LotExpiryEntry e) => e.lotCode != null
      ? 'lot ${e.lotCode}'
      : 'a reviewed package with an unknown lot';

  static String _when(LotExpiryEntry e) =>
      e.precision == 'month' ? '${e.date} (month only)' : e.date;

  static String _kindVerb(LotExpiryEntry e) => switch (e.kind) {
    'use_by' => 'is to be used',
    'best_before' => 'reaches its best-before date',
    _ => 'expires',
  };

  static String _sourceWord(LotExpiryEntry e) => switch (e.source) {
    'demo_registry' => 'registry, demo data',
    'package_review' => 'a member-confirmed package date',
    _ => 'registry',
  };
}
