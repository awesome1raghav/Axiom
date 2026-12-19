import 'dart:async';

import 'package:axiom/app/tokens.dart';
import 'package:axiom/core/live/gs1.dart';
import 'package:axiom/core/providers.dart';
import 'package:axiom/core/scan/scan_lookup.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:axiom/features/scan/scan_result_card.dart';
import 'package:axiom_client/axiom_client.dart' as api;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

api.ScanResolution resolution({
  String requestId = 'scan-1',
  int id = 1,
  String status = 'pending_review',
  String classification = 'gs1',
  api.EquipmentRecord? equipment,
}) => api.ScanResolution(
  requestId: requestId,
  observationId: id,
  replayed: false,
  status: status,
  classification: classification,
  format: 'code128',
  rawPayload: 'raw',
  issues: const [],
  gtin: classification == 'gs1' ? '02001234000017' : null,
  lotCode: classification == 'gs1' ? 'DEMO-A1' : null,
  expiryDate: classification == 'gs1' ? '2027-03-31' : null,
  dateStatus: classification == 'gs1' ? 'upcoming' : null,
  otherLots: const [],
  equipment: equipment,
  evidence: const [],
  unknown: const [],
  scannedAt: DateTime.utc(2026, 12, 20),
  receivedAt: DateTime.utc(2026, 12, 20),
);

class FakeGateway implements ScanGateway {
  final sent = <({String requestId, String raw, String format})>[];
  final confirmed = <int>[];
  final failures = <ScanCallError>[];
  api.ScanResolution Function(String requestId) reply = (id) =>
      resolution(requestId: id);

  @override
  Future<api.ScanResolution> resolve(
    String requestId,
    String rawPayload,
    String format,
    DateTime scannedAt,
  ) async {
    sent.add((requestId: requestId, raw: rawPayload, format: format));
    if (failures.isNotEmpty) throw failures.removeAt(0);
    return reply(requestId);
  }

  @override
  Future<api.ScanResolution> confirm(int observationId) async {
    confirmed.add(observationId);
    return reply('confirm').copyWith(
      observationId: observationId,
      status: 'confirmed',
      confirmedAt: DateTime.utc(2026, 12, 20, 1),
    );
  }
}

Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 5));

void main() {
  late FakeGateway gateway;
  var signedIn = true;
  var ids = 0;

  ScanLookup lookup({List<Duration>? delays}) => ScanLookup(
    gateway: () => gateway,
    signedIn: () => signedIn,
    newRequestId: () => 'scan-${ids++}',
    retryDelays: delays ?? const [Duration(milliseconds: 20)],
  );

  setUp(() {
    gateway = FakeGateway();
    signedIn = true;
    ids = 0;
  });

  test('repeated detections of one code send one request', () async {
    final scans = lookup();
    for (var i = 0; i < 30; i++) {
      scans.observe('2001234000017', CodeFormat.ean13);
    }
    scans.observe('036000291452', CodeFormat.upcA);
    await settle();
    expect(gateway.sent, hasLength(2));
    expect(gateway.sent.first.format, 'ean13');
    expect(gateway.sent.last.raw, '036000291452');
    expect(
      scans.entryFor('2001234000017', CodeFormat.ean13)!.state,
      LookupState.resolved,
    );
    scans.dispose();
  });

  test('a dropped connection is retried with the same request ID', () async {
    gateway.failures.add(const ScanCallError.offline());
    final scans = lookup();
    scans.observe('raw', CodeFormat.code128);
    await settle();
    final entry = scans.entryFor('raw', CodeFormat.code128)!;
    expect(entry.state, LookupState.offline);
    await Future<void>.delayed(const Duration(milliseconds: 40));
    expect(entry.state, LookupState.resolved);
    expect(gateway.sent.map((s) => s.requestId).toSet(), {'scan-0'});
    expect(gateway.sent, hasLength(2));
    scans.dispose();
  });

  test('after the automatic retries, it waits for Retry', () async {
    gateway.failures.addAll(
      List.filled(3, const ScanCallError.offline()),
    );
    final scans = lookup();
    scans.observe('raw', CodeFormat.code128);
    await Future<void>.delayed(const Duration(milliseconds: 60));
    final entry = scans.entryFor('raw', CodeFormat.code128)!;
    expect(entry.state, LookupState.offline);
    expect(gateway.sent, hasLength(2));
    // More detections of the same code do not resend it.
    scans.observe('raw', CodeFormat.code128);
    await settle();
    expect(gateway.sent, hasLength(2));
    await scans.retry(entry);
    expect(entry.state, LookupState.offline);
    gateway.failures.clear();
    await scans.retry(entry);
    expect(entry.state, LookupState.resolved);
    expect(gateway.sent.every((s) => s.requestId == 'scan-0'), isTrue);
    scans.dispose();
  });

  test('signed out, nothing is sent until someone signs in', () async {
    signedIn = false;
    final scans = lookup();
    scans.observe('raw', CodeFormat.qr);
    await settle();
    final entry = scans.entryFor('raw', CodeFormat.qr)!;
    expect(entry.state, LookupState.signedOut);
    expect(gateway.sent, isEmpty);
    signedIn = true;
    scans.observe('raw', CodeFormat.qr);
    await settle();
    expect(entry.state, LookupState.resolved);
    expect(gateway.sent, hasLength(1));
    scans.dispose();
  });

  test('a refused code is not retried', () async {
    gateway.failures.add(const ScanCallError.refused('Unknown format.'));
    final scans = lookup();
    scans.observe('raw', CodeFormat.other);
    await Future<void>.delayed(const Duration(milliseconds: 40));
    final entry = scans.entryFor('raw', CodeFormat.other)!;
    expect(entry.state, LookupState.refused);
    expect(entry.message, 'Unknown format.');
    expect(gateway.sent, hasLength(1));
    scans.dispose();
  });

  test('nothing is confirmed without the explicit call', () async {
    final scans = lookup();
    scans.observe('raw', CodeFormat.code128);
    await settle();
    final entry = scans.entryFor('raw', CodeFormat.code128)!;
    expect(entry.confirmed, isFalse);
    expect(gateway.confirmed, isEmpty);
    await scans.confirm(entry);
    expect(gateway.confirmed, [1]);
    expect(entry.confirmed, isTrue);
    expect(entry.canConfirm, isFalse);
    scans.dispose();
  });

  test('an invalid code cannot be confirmed', () async {
    gateway.reply = (id) =>
        resolution(requestId: id, classification: 'invalid');
    final scans = lookup();
    scans.observe('1728010112345', CodeFormat.ean13);
    await settle();
    final entry = scans.entryFor('1728010112345', CodeFormat.ean13)!;
    expect(entry.canConfirm, isFalse);
    await scans.confirm(entry);
    expect(gateway.confirmed, isEmpty);
    scans.dispose();
  });

  test('every screen shares one duplicate guard in an app run', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final first = container.read(scanLookupProvider);
    first.observe('2001234000017', CodeFormat.ean13);
    final second = container.read(scanLookupProvider);
    expect(identical(first, second), isTrue);
    // No client in this container, so the code is held as local only.
    expect(
      second.entryFor('2001234000017', CodeFormat.ean13)!.state,
      LookupState.signedOut,
    );
  });

  group('result card', () {
    Future<void> show(
      WidgetTester tester,
      ScanLookup scans,
      LookupEntry entry, {
      void Function(api.EquipmentRecord)? onContinue,
    }) => tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: AxiomAppTheme(
          tokens: AxiomTokens.dark,
          child: SingleChildScrollView(
            child: ListenableBuilder(
              listenable: scans,
              builder: (context, _) => ScanResultCard(
                entry: entry,
                onConfirm: () => scans.confirm(entry),
                onRetry: () => scans.retry(entry),
                onContinue: onContinue ?? (_) {},
              ),
            ),
          ),
        ),
      ),
    );

    testWidgets('a pending lookup is shown as the local reading', (
      tester,
    ) async {
      final hold = Completer<api.ScanResolution>();
      final slow = _SlowGateway(hold.future);
      final scans = ScanLookup(
        gateway: () => slow,
        signedIn: () => true,
        newRequestId: () => 'scan-x',
      );
      scans.observe('raw', CodeFormat.code128);
      await show(tester, scans, scans.entryFor('raw', CodeFormat.code128)!);
      expect(find.text('LOCAL READING · CHECKING THE SERVER'), findsOneWidget);
      hold.complete(resolution(requestId: 'scan-x'));
      await tester.pump();
      expect(find.text('SERVER RESULT · AWAITING YOUR REVIEW'), findsOneWidget);
      scans.dispose();
    });

    testWidgets('equipment continues only after explicit confirmation', (
      tester,
    ) async {
      final unit = api.EquipmentRecord(
        labelCode: 'AXIOM:EQ:TA1-DEMO-001',
        name: 'Training Assembly TA-1, demo unit 001',
        referenceId: 'ref-ta1',
        source: 'AXIOM demo registry',
        isDemo: true,
      );
      gateway.reply = (id) => resolution(
        requestId: id,
        classification: 'equipment',
        equipment: unit,
      );
      final scans = lookup();
      scans.observe('AXIOM:EQ:TA1-DEMO-001', CodeFormat.qr);
      await tester.runAsync(settle);
      api.EquipmentRecord? opened;
      final entry = scans.entryFor('AXIOM:EQ:TA1-DEMO-001', CodeFormat.qr)!;
      await show(tester, scans, entry, onContinue: (e) => opened = e);
      expect(find.textContaining('Continue to'), findsNothing);
      expect(find.textContaining('Demonstration record'), findsOneWidget);

      await tester.tap(find.text('I checked this — confirm observation'));
      await tester.runAsync(settle);
      await tester.pump();
      expect(find.text('SERVER RESULT · CONFIRMED BY YOU'), findsOneWidget);
      await tester.tap(find.textContaining('Continue to'));
      expect(opened?.referenceId, 'ref-ta1');
      scans.dispose();
    });

    testWidgets('offline offers Retry and keeps the local label', (
      tester,
    ) async {
      gateway.failures.add(const ScanCallError.offline());
      final scans = lookup(delays: const []);
      scans.observe('raw', CodeFormat.code128);
      await tester.runAsync(settle);
      final entry = scans.entryFor('raw', CodeFormat.code128)!;
      await show(tester, scans, entry);
      expect(find.text('LOCAL READING · SERVER UNREACHABLE'), findsOneWidget);
      await tester.tap(find.text('Retry now'));
      await tester.runAsync(settle);
      await tester.pump();
      expect(find.text('SERVER RESULT · AWAITING YOUR REVIEW'), findsOneWidget);
      expect(gateway.sent.map((s) => s.requestId).toSet(), {'scan-0'});
      scans.dispose();
    });
  });
}

class _SlowGateway implements ScanGateway {
  _SlowGateway(this.answer);
  final Future<api.ScanResolution> answer;

  @override
  Future<api.ScanResolution> resolve(
    String requestId,
    String rawPayload,
    String format,
    DateTime scannedAt,
  ) => answer;

  @override
  Future<api.ScanResolution> confirm(int observationId) => answer;
}
