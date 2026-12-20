import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:axiom_client/axiom_client.dart' as api;

import '../ports/ports.dart';

/// The workspace and package calls, behind a port so screens can be tested.
abstract class WorkspaceGateway {
  Future<List<api.WorkspaceSummary>> mine();
  Future<api.WorkspaceSummary> create(String name);
  Future<api.WorkspaceInviteCode> invite(int workspaceId);
  Future<api.WorkspaceSummary> join(String code);
  Future<List<api.PackageObservation>> list(int workspaceId);
  Future<api.PackageObservation> submit({
    required int workspaceId,
    required String packageId,
    required DateTime capturedAt,
    String? rawBarcode,
    String? barcodeFormat,
    String? printedText,
    required String sourceType,
    String? ocrEngine,
  });
  Future<api.PackageObservation> review({
    required int workspaceId,
    required int observationId,
    required int expectedVersion,
    required String kind,
    required String date,
    required String precision,
  });
  Future<api.PackageObservation> uploadCrop(
    int workspaceId,
    int observationId,
    Uint8List bytes,
  );
  Future<Uint8List?> readCrop(int workspaceId, int observationId);
  Stream<api.WorkspaceEvent> watch(int workspaceId);
}

class ServerpodWorkspaceGateway implements WorkspaceGateway {
  ServerpodWorkspaceGateway(this.client);
  final api.Client client;

  @override
  Future<List<api.WorkspaceSummary>> mine() =>
      _call(() => client.workspaces.mine());

  @override
  Future<api.WorkspaceSummary> create(String name) =>
      _call(() => client.workspaces.create(name));

  @override
  Future<api.WorkspaceInviteCode> invite(int workspaceId) =>
      _call(() => client.workspaces.createInvite(workspaceId));

  @override
  Future<api.WorkspaceSummary> join(String code) =>
      _call(() => client.workspaces.join(code));

  @override
  Future<List<api.PackageObservation>> list(int workspaceId) =>
      _call(() => client.package.list(workspaceId));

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
  }) => _call(
    () => client.package.submitDateObservation(
      workspaceId,
      packageId,
      capturedAt,
      rawBarcode,
      barcodeFormat,
      printedText,
      sourceType,
      ocrEngine,
    ),
  );

  @override
  Future<api.PackageObservation> review({
    required int workspaceId,
    required int observationId,
    required int expectedVersion,
    required String kind,
    required String date,
    required String precision,
  }) => _call(
    () => client.package.reviewDateObservation(
      workspaceId,
      observationId,
      expectedVersion,
      kind,
      date,
      precision,
    ),
  );

  @override
  Future<api.PackageObservation> uploadCrop(
    int workspaceId,
    int observationId,
    Uint8List bytes,
  ) => _call(
    () => client.package.uploadCrop(
      workspaceId,
      observationId,
      ByteData.sublistView(bytes),
    ),
  );

  @override
  Future<Uint8List?> readCrop(int workspaceId, int observationId) async {
    final data = await _call(
      () => client.package.readCrop(workspaceId, observationId),
    );
    return data?.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  }

  @override
  Stream<api.WorkspaceEvent> watch(int workspaceId) =>
      client.package.watch(workspaceId);

  Future<T> _call<T>(Future<T> Function() send) async {
    try {
      return await send().timeout(const Duration(seconds: 30));
    } on api.WorkspaceFailure catch (failure) {
      throw AxiomFailure(failure.message);
    } on api.ServerpodClientUnauthorized {
      throw const AxiomFailure('Sign in to use shared workspaces.');
    } on TimeoutException {
      throw const AxiomFailure(
        'The server did not answer in time. Nothing new was confirmed; try '
        'again.',
      );
    } on AxiomFailure {
      rethrow;
    } catch (_) {
      throw const AxiomFailure(
        'The server could not be reached. Try again; a retry will not '
        'duplicate the package.',
      );
    }
  }
}

/// One ID per physical package, made when the user starts a new package
/// and reused on every retry of that package.
String newPackageId() {
  final random = Random.secure();
  final buffer = StringBuffer('pkg-');
  for (var i = 0; i < 16; i++) {
    buffer.write(random.nextInt(256).toRadixString(16).padLeft(2, '0'));
  }
  return buffer.toString();
}

/// Plain words for the stored kinds.
String dateKindLabel(String kind) => switch (kind) {
  'expiry' => 'Expiry',
  'use_by' => 'Use by',
  'best_before' => 'Best before',
  'manufactured' => 'Manufactured',
  _ => 'Unknown kind',
};
