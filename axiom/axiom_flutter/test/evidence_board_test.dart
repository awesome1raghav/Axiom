import 'dart:async';
import 'dart:typed_data';

import 'package:axiom/core/ocr/text_recognizer_stub.dart' as stub;
import 'package:axiom/core/ports/ports.dart';
import 'package:axiom/core/workspace/evidence_board.dart';
import 'package:axiom/core/workspace/workspace_gateway.dart';
import 'package:axiom_client/axiom_client.dart' as api;
import 'package:flutter_test/flutter_test.dart';

api.PackageObservation obs(int id, String packageId, {int version = 1}) =>
    api.PackageObservation(
      id: id,
      workspaceId: 1,
      packageId: packageId,
      authorId: 'a',
      capturedAt: DateTime.utc(2026),
      receivedAt: DateTime.utc(2026),
      sourceType: 'manual',
      printedText: 'EXP 31/03/2027',
      candidates: const [],
      candidateDate: '2027-03-31',
      issues: const [],
      status: 'pending_review',
      version: version,
    );

class FakeGateway implements WorkspaceGateway {
  final submitted = <String>[];
  final sources = <String>[];
  var uploads = 0;
  var failUploadOnce = false;
  var failSubmitOnce = false;
  var conflict = false;
  var lists = 0;
  final events = StreamController<api.WorkspaceEvent>.broadcast();

  @override
  Future<api.PackageObservation> submit({
    required int workspaceId,
    required String packageId,
    required DateTime capturedAt,
    String? rawBarcode,
    String? barcodeFormat,
    String? printedText,
    required String sourceType,
    String? ocrEngine,
  }) async {
    submitted.add(packageId);
    sources.add(sourceType);
    if (failSubmitOnce) {
      failSubmitOnce = false;
      throw const AxiomFailure('offline');
    }
    return obs(submitted.length, packageId);
  }

  @override
  Future<api.PackageObservation> uploadCrop(
    int workspaceId,
    int observationId,
    Uint8List bytes,
  ) async {
    uploads++;
    if (failUploadOnce) {
      failUploadOnce = false;
      throw const AxiomFailure('storage');
    }
    return obs(observationId, 'x').copyWith(cropPath: 'workspace/1/p');
  }

  @override
  Future<api.PackageObservation> review({
    required int workspaceId,
    required int observationId,
    required int expectedVersion,
    required String kind,
    required String date,
    required String precision,
  }) async {
    if (conflict) throw const AxiomFailure('Someone changed this package.');
    return obs(observationId, 'x', version: expectedVersion + 1).copyWith(
      status: 'confirmed',
      confirmedDate: date,
    );
  }

  @override
  Future<List<api.PackageObservation>> list(int workspaceId) async {
    lists++;
    return const [];
  }

  @override
  Stream<api.WorkspaceEvent> watch(int workspaceId) => events.stream;

  @override
  noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('a retry after a failed save reuses the same package ID', () async {
    final g = FakeGateway()..failSubmitOnce = true;
    final board = EvidenceBoard(g, 1);
    final draft = PackageDraft();
    await expectLater(
      board.submit(draft, 'EXP 31/03/2027'),
      throwsA(isA<AxiomFailure>()),
    );
    await board.submit(draft, 'EXP 31/03/2027');
    expect(g.submitted, [draft.packageId, draft.packageId]);
    expect(board.items, hasLength(1));
  });

  test('New package makes a different ID', () {
    expect(PackageDraft().packageId, isNot(PackageDraft().packageId));
    expect(PackageDraft().packageId, matches(RegExp(r'^pkg-[0-9a-f]{32}$')));
  });

  test('a failed photo upload is retried without resubmitting', () async {
    final g = FakeGateway()..failUploadOnce = true;
    final board = EvidenceBoard(g, 1);
    final draft = PackageDraft()..photo = Uint8List.fromList([1, 2, 3]);
    await expectLater(
      board.submit(draft, 'EXP 31/03/2027'),
      throwsA(isA<AxiomFailure>()),
    );
    final done = await board.submit(draft, 'EXP 31/03/2027');
    expect(g.submitted, hasLength(1));
    expect(g.uploads, 2);
    expect(done.cropPath, isNotNull);
    await board.submit(draft, 'EXP 31/03/2027');
    expect(g.uploads, 2, reason: 'attached at most once');
  });

  test('recognised text is recorded as OCR only while unedited', () {
    final d = PackageDraft()
      ..ocrEngine = 'ML Kit'
      ..ocrText = 'EXP 31/03/2027';
    expect(d.sourceFor('EXP 31/03/2027'), 'ocr');
    expect(d.sourceFor('EXP 31/03/2028'), 'manual');
    expect(PackageDraft().sourceFor(''), 'barcode_only');
  });

  test('a stale review reloads the list and reports the conflict', () async {
    final g = FakeGateway()..conflict = true;
    final board = EvidenceBoard(g, 1);
    await expectLater(
      board.review(
        obs(1, 'p'),
        kind: 'expiry',
        date: '2027-03-31',
        precision: 'day',
      ),
      throwsA(isA<AxiomFailure>()),
    );
    expect(g.lists, 1);
  });

  test('live events add packages; revoked clears them', () async {
    final g = FakeGateway();
    final board = EvidenceBoard(g, 1);
    await board.start();
    g.events.add(
      api.WorkspaceEvent(
        workspaceId: 1,
        kind: 'package',
        observation: obs(7, 'p7'),
      ),
    );
    await Future<void>.delayed(Duration.zero);
    expect(board.items.single.id, 7);
    g.events.add(
      api.WorkspaceEvent(
        workspaceId: 1,
        kind: 'package',
        observation: obs(7, 'p7'),
      ),
    );
    await Future<void>.delayed(Duration.zero);
    expect(board.items, hasLength(1));
    g.events.add(api.WorkspaceEvent(workspaceId: 1, kind: 'revoked'));
    await Future<void>.delayed(Duration.zero);
    expect(board.items, isEmpty);
    expect(board.live, LiveState.revoked);
    board.dispose();
  });

  test('without an engine, recognition says so instead of guessing', () async {
    final reader = stub.createReader();
    expect(reader.available, isFalse);
    expect(reader.unavailableReason, contains('Type the date'));
    expect(() => reader.read(Uint8List(0)), throwsUnsupportedError);
  });
}
