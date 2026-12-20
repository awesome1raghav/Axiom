import 'dart:async';

import 'package:axiom_client/axiom_client.dart' as api;
import 'package:flutter/foundation.dart';

import '../ports/ports.dart';
import 'workspace_gateway.dart';

/// One physical package being recorded. Its [packageId] is made once and
/// reused by every retry, so a lost response never creates a second
/// package. "New package" replaces the whole draft.
class PackageDraft {
  PackageDraft() : packageId = newPackageId();

  final String packageId;
  final DateTime capturedAt = DateTime.now().toUtc();
  Uint8List? photo;
  String? photoMime;

  /// Set only when the text came from a real recognition engine.
  String? ocrEngine;
  String? ocrText;
  String? rawBarcode;
  String? barcodeFormat;

  api.PackageObservation? stored;
  bool photoAttached = false;

  /// Typed or recognised text decides the source. Recognised text the
  /// person then edited is still recorded as recognised, with both kept.
  String sourceFor(String text) {
    if (text.trim().isEmpty) return 'barcode_only';
    return ocrEngine != null && ocrText == text ? 'ocr' : 'manual';
  }
}

enum LiveState { connecting, live, paused, revoked }

/// A workspace's packages, kept current by the member-only server stream.
class EvidenceBoard extends ChangeNotifier {
  EvidenceBoard(this.gateway, this.workspaceId);

  final WorkspaceGateway gateway;
  final int workspaceId;

  List<api.PackageObservation> items = const [];
  bool loading = true;
  String? error;
  LiveState live = LiveState.connecting;
  StreamSubscription<api.WorkspaceEvent>? _events;
  bool _disposed = false;

  Future<void> start() async {
    await reload();
    _listen();
  }

  Future<void> reload() async {
    loading = true;
    _notify();
    try {
      items = await gateway.list(workspaceId);
      error = null;
    } on AxiomFailure catch (failure) {
      error = failure.message;
    } finally {
      loading = false;
      _notify();
    }
  }

  void _listen() {
    unawaited(_events?.cancel());
    live = LiveState.connecting;
    _events = gateway
        .watch(workspaceId)
        .listen(
          (event) {
            if (event.kind == 'revoked') {
              live = LiveState.revoked;
              items = const [];
              _notify();
              return;
            }
            live = LiveState.live;
            final row = event.observation;
            if (row != null) _upsert(row);
            _notify();
          },
          onError: (Object _) {
            if (live != LiveState.revoked) live = LiveState.paused;
            _notify();
          },
          onDone: () {
            if (live != LiveState.revoked) live = LiveState.paused;
            _notify();
          },
        );
    // The stream sends nothing until a change, so an open subscription is
    // the only evidence it is live.
    live = LiveState.live;
    _notify();
  }

  Future<void> reconnect() async {
    await reload();
    _listen();
  }

  /// Sends the draft. Safe to call again after a failure: the same package
  /// ID returns the stored record, and the photo is attached at most once.
  Future<api.PackageObservation> submit(PackageDraft draft, String text) async {
    final trimmed = text.trim();
    final stored =
        draft.stored ??
        await gateway.submit(
          workspaceId: workspaceId,
          packageId: draft.packageId,
          capturedAt: draft.capturedAt,
          rawBarcode: draft.rawBarcode,
          barcodeFormat: draft.rawBarcode == null ? null : draft.barcodeFormat,
          printedText: trimmed.isEmpty ? null : trimmed,
          sourceType: draft.sourceFor(trimmed),
          ocrEngine: draft.sourceFor(trimmed) == 'ocr' ? draft.ocrEngine : null,
        );
    draft.stored = stored;
    _upsert(stored);
    _notify();
    final photo = draft.photo;
    if (photo != null && !draft.photoAttached) {
      final withPhoto = await gateway.uploadCrop(
        workspaceId,
        stored.id!,
        photo,
      );
      draft
        ..stored = withPhoto
        ..photoAttached = true;
      _upsert(withPhoto);
      _notify();
      return withPhoto;
    }
    return stored;
  }

  /// The person's explicit decision. A stale version is refused by the
  /// server; the list is then reloaded so they review the current record.
  Future<api.PackageObservation> review(
    api.PackageObservation row, {
    required String kind,
    required String date,
    required String precision,
  }) async {
    try {
      final updated = await gateway.review(
        workspaceId: workspaceId,
        observationId: row.id!,
        expectedVersion: row.version,
        kind: kind,
        date: date,
        precision: precision,
      );
      _upsert(updated);
      _notify();
      return updated;
    } on AxiomFailure {
      await reload();
      rethrow;
    }
  }

  void _upsert(api.PackageObservation row) {
    final next = [...items];
    final at = next.indexWhere((r) => r.id == row.id);
    if (at >= 0) {
      if (next[at].version > row.version) return;
      next[at] = row;
    } else {
      next.insert(0, row);
    }
    items = next;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_events?.cancel());
    super.dispose();
  }
}
