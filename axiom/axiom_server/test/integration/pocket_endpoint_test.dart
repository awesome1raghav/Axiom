import 'package:axiom_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Pocket Lab PostgreSQL', (sessions, endpoints) {
    test(
      'scores a run, protects ownership, and publishes one result',
      () async {
        final owner = sessions.copyWith(
          authentication: AuthenticationOverride.authenticationInfo(
            'tester-one',
            {},
          ),
        );
        final stranger = sessions.copyWith(
          authentication: AuthenticationOverride.authenticationInfo(
            'tester-two',
            {},
          ),
        );
        final run = await endpoints.motion.start(owner);
        final readings = [
          for (final target in run.targets)
            ...List.filled(run.samplesPerTarget, target),
        ];
        await expectLater(
          endpoints.motion.finish(stranger, run.runId, readings),
          throwsA(isA<MotionRejected>()),
        );
        await expectLater(
          endpoints.motion.finish(owner, run.runId, readings),
          throwsA(isA<MotionRejected>()),
        );
        await MotionRun.db.updateWhere(
          owner.build(),
          where: (row) => row.id.equals(run.runId),
          columnValues: (row) => [
            row.startedAt(
              DateTime.now().toUtc().subtract(const Duration(seconds: 9)),
            ),
          ],
        );
        await expectLater(
          endpoints.motion.finish(owner, run.runId, [101]),
          throwsA(isA<MotionRejected>()),
        );
        final result = await endpoints.motion.finish(
          owner,
          run.runId,
          readings,
        );
        expect(result.points, 1000);
        final retry = await endpoints.motion.finish(owner, run.runId, readings);
        expect(retry.completedAt, result.completedAt);
        final board = await endpoints.scoreboard.top(sessions);
        expect(
          board.where((row) => row.runId == run.runId).single.points,
          1000,
        );
      },
    );

    test('records only one copy of an access email', () async {
      expect(await endpoints.access.status(sessions), isTrue);
      expect(await endpoints.access.request(sessions, 'incomplete'), isFalse);
      expect(
        await endpoints.access.request(sessions, 'fixture@example.test'),
        isTrue,
      );
      expect(
        await endpoints.access.request(sessions, 'FIXTURE@example.test'),
        isTrue,
      );
      expect(
        await AccessRequest.db.count(
          sessions.build(),
          where: (row) => row.email.equals('fixture@example.test'),
        ),
        1,
      );
    });
  });
}
