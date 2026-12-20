import 'dart:typed_data';
import 'package:axiom_server/src/generated/protocol.dart';
import 'package:cryptography/cryptography.dart';
import 'package:test/test.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Private reconstruction', (sessions, endpoints) {
    final a = sessions.copyWith(
      authentication: AuthenticationOverride.authenticationInfo(
        'reconstruction-a',
        {},
      ),
    );
    final b = sessions.copyWith(
      authentication: AuthenticationOverride.authenticationInfo(
        'reconstruction-b',
        {},
      ),
    );
    final image = Uint8List.fromList([255, 216, 255, 0]);
    Matcher fails(String code) => throwsA(
      isA<ReconstructionFailure>().having((f) => f.code, 'code', code),
    );

    Future<ReconstructionJob> seed() async {
      final db = a.build();
      addTearDown(db.close);
      final now = DateTime.now().toUtc();
      await StoredInspection.db.insertRow(
        db,
        StoredInspection(
          owner: 'reconstruction-a',
          sessionKey: 'local-photo-session',
          createdAt: now,
          updatedAt: now,
          version: 1,
          contentJson: '{}',
        ),
      );
      final digest = (await Sha256().hash(
        image,
      )).bytes.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
      return ReconstructionJob.db.insertRow(
        db,
        ReconstructionJob(
          owner: 'reconstruction-a',
          sessionKey: 'local-photo-session',
          requestId: 'preview-request-1',
          workerId: 'a' * 32,
          inputDigest: digest,
          createdAt: now,
          status: 'failed',
          message: 'Fixture only',
        ),
      );
    }

    test('anonymous requests cannot inspect or start jobs', () async {
      await expectLater(
        endpoints.reconstruction.latest(sessions, 'local-photo-session'),
        throwsException,
      );
      await expectLater(
        endpoints.reconstruction.status(sessions, 1),
        throwsException,
      );
    });
    test('another account cannot see metadata, status or model', () async {
      final row = await seed();
      expect(
        (await endpoints.reconstruction.latest(a, 'local-photo-session'))!.id,
        row.id,
      );
      await expectLater(
        endpoints.reconstruction.latest(b, 'local-photo-session'),
        fails('not_found'),
      );
      await expectLater(
        endpoints.reconstruction.status(b, row.id!),
        fails('not_found'),
      );
      await expectLater(
        endpoints.reconstruction.model(b, row.id!),
        fails('not_found'),
      );
    });
    test('same request replays; different evidence conflicts', () async {
      final row = await seed();
      final replay = await endpoints.reconstruction.start(
        a,
        row.sessionKey,
        row.requestId,
        ByteData.sublistView(image),
      );
      expect(replay.id, row.id);
      await expectLater(
        endpoints.reconstruction.start(
          a,
          row.sessionKey,
          row.requestId,
          ByteData.sublistView(Uint8List.fromList([255, 216, 255, 1])),
        ),
        fails('conflict'),
      );
    });
    test(
      'invalid photos rejected and unfinished models are not readable',
      () async {
        final row = await seed();
        await expectLater(
          endpoints.reconstruction.start(
            a,
            row.sessionKey,
            'valid-request-id',
            ByteData(4),
          ),
          fails('invalid'),
        );
        await expectLater(
          endpoints.reconstruction.model(a, row.id!),
          fails('not_ready'),
        );
      },
    );
    test('only owner can retrieve a ready private model', () async {
      final row = await seed();
      final db = a.build();
      addTearDown(db.close);
      final bytes = ByteData(24);
      await db.storage.storeFile(
        storageId: 'private',
        path: 'reconstruction/test.glb',
        byteData: bytes,
      );
      row
        ..status = 'ready'
        ..modelPath = 'reconstruction/test.glb';
      await ReconstructionJob.db.updateRow(db, row);
      expect(
        (await endpoints.reconstruction.model(a, row.id!)).lengthInBytes,
        24,
      );
      await expectLater(
        endpoints.reconstruction.model(b, row.id!),
        fails('not_found'),
      );
    });
  });
}
