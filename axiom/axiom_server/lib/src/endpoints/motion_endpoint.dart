import 'dart:math';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

const samplesPerTarget = 10;
const sampleIntervalMs = 200;
const targetCount = 4;

int scoreMotionRun(List<int> targets, List<int> samples) {
  if (targets.length != targetCount ||
      samples.length != targetCount * samplesPerTarget ||
      samples.any((sample) => sample < -100 || sample > 100)) {
    throw MotionRejected(
      message: 'This run needs a complete set of tilt readings.',
    );
  }

  var accuracy = 0;
  var count = 0;
  for (var segment = 0; segment < targetCount; segment++) {
    // The first 400 ms of each segment let the player reach the new target.
    for (var tick = 2; tick < samplesPerTarget; tick++) {
      final error =
          (samples[segment * samplesPerTarget + tick] - targets[segment]).abs();
      accuracy += max(0, 30 - error);
      count++;
    }
  }
  return (1000 * accuracy / (30 * count)).round();
}

class MotionEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  Future<MotionChallenge> start(Session session) async {
    final owner = session.authenticated!.userIdentifier;
    final now = DateTime.now().toUtc();
    final recent = await MotionRun.db.count(
      session,
      where: (row) =>
          row.owner.equals(owner) &
          (row.startedAt > now.subtract(const Duration(minutes: 1))),
    );
    if (recent >= 8) {
      throw MotionRejected(
        message: 'Wait a moment before starting another run.',
      );
    }

    final direction = Random().nextBool() ? 1 : -1;
    final run = await MotionRun.db.insertRow(
      session,
      MotionRun(
        owner: owner,
        targets: [32 * direction, -32 * direction, 17 * direction, 0],
        startedAt: now,
      ),
    );
    return MotionChallenge(
      runId: run.id!,
      targets: run.targets,
      sampleIntervalMs: sampleIntervalMs,
      samplesPerTarget: samplesPerTarget,
    );
  }

  Future<MotionStanding> finish(
    Session session,
    int runId,
    List<int> samples,
  ) async {
    final owner = session.authenticated!.userIdentifier;
    final run = await MotionRun.db.findById(session, runId);
    if (run == null || run.owner != owner) {
      throw MotionRejected(
        message: 'This run is unavailable for your account.',
      );
    }
    if (run.completedAt != null) return _standing(run);

    final now = DateTime.now().toUtc();
    final elapsed = now.difference(run.startedAt);
    if (elapsed < const Duration(seconds: 8) ||
        elapsed > const Duration(minutes: 4)) {
      throw MotionRejected(
        message: 'This run expired or was stopped early. Start a fresh run.',
      );
    }
    final points = scoreMotionRun(run.targets, samples);
    final completed = await MotionRun.db.updateWhere(
      session,
      where: (row) =>
          row.id.equals(runId) &
          row.owner.equals(owner) &
          row.completedAt.equals(null),
      columnValues: (row) => [row.points(points), row.completedAt(now)],
    );
    // A retry of an already saved result returns the original standing.
    return _standing(
      completed.isEmpty
          ? (await MotionRun.db.findById(session, runId))!
          : completed.single,
    );
  }
}

class ScoreboardEndpoint extends Endpoint {
  Future<List<MotionStanding>> top(Session session) async {
    final rows = await MotionRun.db.find(
      session,
      where: (row) => row.completedAt.notEquals(null),
      orderByList: (row) => [
        row.points.desc(),
        row.id.asc(),
      ],
      limit: 12,
    );
    return rows.map(_standing).toList();
  }
}

MotionStanding _standing(MotionRun run) => MotionStanding(
  runId: run.id!,
  points: run.points!,
  completedAt: run.completedAt!,
);
