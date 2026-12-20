import 'dart:convert';
import 'dart:typed_data';
import 'package:cryptography/cryptography.dart';
import 'package:serverpod/serverpod.dart';
import '../generated/protocol.dart';
import '../reconstruction/local_worker.dart';

class ReconstructionEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;
  @override
  bool get logSessions => false;

  Future<void> _session(Session session, String key) async {
    final row = await StoredInspection.db.findFirstRow(
      session,
      where: (r) =>
          r.owner.equals(session.authenticated!.userIdentifier) &
          r.sessionKey.equals(key),
    );
    if (row == null) {
      throw ReconstructionFailure(
        code: 'not_found',
        message: 'Session unavailable in this account.',
      );
    }
  }

  Future<ReconstructionJob?> latest(Session session, String sessionKey) async {
    await _session(session, sessionKey);
    return ReconstructionJob.db.findFirstRow(
      session,
      where: (r) =>
          r.owner.equals(session.authenticated!.userIdentifier) &
          r.sessionKey.equals(sessionKey),
      orderByList: (r) => [r.createdAt.desc(), r.id.desc()],
    );
  }

  Future<ReconstructionJob> start(
    Session session,
    String sessionKey,
    String requestId,
    ByteData image,
  ) async {
    await _session(session, sessionKey);
    final bytes = image.buffer.asUint8List(
      image.offsetInBytes,
      image.lengthInBytes,
    );
    final jpeg =
        bytes.length >= 3 &&
        bytes[0] == 255 &&
        bytes[1] == 216 &&
        bytes[2] == 255;
    final png =
        bytes.length >= 8 &&
        bytes[0] == 137 &&
        bytes[1] == 80 &&
        bytes[2] == 78 &&
        bytes[3] == 71;
    final webp =
        bytes.length >= 12 &&
        ascii.decode(bytes.sublist(0, 4), allowInvalid: true) == 'RIFF' &&
        ascii.decode(bytes.sublist(8, 12), allowInvalid: true) == 'WEBP';
    if (!RegExp(r'^[A-Za-z0-9-]{8,64}$').hasMatch(requestId) ||
        bytes.length > 7 * 1024 * 1024 ||
        !(jpeg || png || webp)) {
      throw ReconstructionFailure(
        code: 'invalid',
        message: 'Choose a JPEG, PNG or WebP photo below 7 MB.',
      );
    }
    final owner = session.authenticated!.userIdentifier;
    final digest = (await Sha256().hash(
      bytes,
    )).bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    final existing = await ReconstructionJob.db.findFirstRow(
      session,
      where: (r) => r.owner.equals(owner) & r.requestId.equals(requestId),
    );
    if (existing != null) {
      if (existing.inputDigest != digest || existing.sessionKey != sessionKey) {
        throw ReconstructionFailure(
          code: 'conflict',
          message: 'This request already belongs to another photo.',
        );
      }
      return existing;
    }
    final worker = LocalReconstructionWorker.configured(
      session.serverpod.runMode,
    );
    if (worker == null) {
      throw ReconstructionFailure(
        code: 'unavailable',
        message: 'Local 3D generation is not configured on this server.',
      );
    }
    try {
      if (await ReconstructionJob.db.count(
            session,
            where: (r) => r.owner.equals(owner),
          ) >=
          20) {
        throw ReconstructionFailure(
          code: 'limit',
          message: 'This account has reached the local preview limit.',
        );
      }
      final job = ReconstructionJob(
        owner: owner,
        sessionKey: sessionKey,
        requestId: requestId,
        workerId: const Uuid().v4().toString().replaceAll('-', ''),
        inputDigest: digest,
        createdAt: DateTime.now().toUtc(),
        status: 'queued',
        message: 'Waiting for the local GPU.',
      );
      final ReconstructionJob stored;
      try {
        stored = await ReconstructionJob.db.insertRow(session, job);
      } on DatabaseUniqueViolationException {
        final winner = await ReconstructionJob.db.findFirstRow(
          session,
          where: (r) => r.owner.equals(owner) & r.requestId.equals(requestId),
        );
        if (winner == null ||
            winner.inputDigest != digest ||
            winner.sessionKey != sessionKey) {
          throw ReconstructionFailure(
            code: 'conflict',
            message: 'Request conflict.',
          );
        }
        return winner;
      }
      try {
        final response = await worker.call(
          '/jobs',
          body: {'id': stored.workerId, 'image': base64Encode(bytes)},
        );
        if (response.statusCode != 200 && response.statusCode != 202) {
          stored
            ..status = 'failed'
            ..message =
                'The local worker is busy or unavailable. Retry shortly.';
        }
      } catch (_) {
        // Worker may have accepted the job before the response was lost.
        stored.message = 'Checking the local worker. Keep this page open.';
      }
      return await ReconstructionJob.db.updateRow(session, stored);
    } finally {
      worker.close();
    }
  }

  Future<ReconstructionJob> status(Session session, int jobId) async {
    final row = await _owned(session, jobId);
    if (row.status == 'ready' || row.status == 'failed') return row;
    final worker = LocalReconstructionWorker.configured(
      session.serverpod.runMode,
    );
    if (worker == null) return row;
    try {
      final response = await worker.call('/jobs/${row.workerId}');
      if (response.statusCode == 404) {
        row
          ..status = 'failed'
          ..message = 'The local worker restarted. Generate a new preview.';
      } else if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map;
        final state = data['status'];
        if (state == 'ready') {
          final triangles = data['triangles'];
          final result = await worker.call('/jobs/${row.workerId}/result');
          if (result.statusCode != 200 ||
              !LocalReconstructionWorker.validGlb(result.bodyBytes) ||
              triangles is! int ||
              triangles <= 0 ||
              triangles > 100000) {
            throw const FormatException('Invalid generated model');
          }
          final path = 'reconstruction/${row.workerId}.glb';
          await session.storage.storeFile(
            storageId: 'private',
            path: path,
            byteData: ByteData.sublistView(result.bodyBytes),
          );
          row
            ..status = 'ready'
            ..message = 'AI-generated approximation'
            ..modelPath = path
            ..triangles = triangles;
        } else if (state == 'failed') {
          row
            ..status = 'failed'
            ..message =
                'Local generation failed. Close other GPU apps and retry.';
        } else if (state == 'running') {
          row
            ..status = 'running'
            ..message =
                'Generating locally. The first run downloads model weights.';
        }
      }
    } catch (_) {
      row.message = 'Local worker unavailable. Check that it is running.';
    } finally {
      worker.close();
    }
    if (DateTime.now().toUtc().difference(row.createdAt) >
            const Duration(minutes: 15) &&
        row.status != 'ready') {
      row
        ..status = 'failed'
        ..message = 'Generation timed out. Check the local worker and retry.';
    }
    return ReconstructionJob.db.updateRow(session, row);
  }

  Future<ByteData> model(Session session, int jobId) async {
    final row = await _owned(session, jobId);
    if (row.status != 'ready' || row.modelPath == null) {
      throw ReconstructionFailure(
        code: 'not_ready',
        message: 'The model is not ready.',
      );
    }
    final bytes = await session.storage.retrieveFile(
      storageId: 'private',
      path: row.modelPath!,
    );
    return bytes;
  }

  Future<ReconstructionJob> _owned(Session session, int id) async {
    final row = await ReconstructionJob.db.findFirstRow(
      session,
      where: (r) =>
          r.id.equals(id) &
          r.owner.equals(session.authenticated!.userIdentifier),
    );
    if (row == null) {
      throw ReconstructionFailure(
        code: 'not_found',
        message: 'Preview unavailable in this account.',
      );
    }
    await _session(session, row.sessionKey);
    return row;
  }
}
