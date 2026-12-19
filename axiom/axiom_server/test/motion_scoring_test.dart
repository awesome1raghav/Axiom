import 'package:axiom_server/src/endpoints/motion_endpoint.dart';
import 'package:test/test.dart';

void main() {
  const targets = [32, -32, 17, 0];

  test('perfect readings score 1000 and missed targets score zero', () {
    final exact = [
      for (final target in targets) ...List.filled(samplesPerTarget, target),
    ];
    expect(scoreMotionRun(targets, exact), 1000);
    expect(scoreMotionRun(targets, List.filled(exact.length, 100)), 0);
  });

  test('initial transition samples do not affect steady tilt score', () {
    final samples = [
      for (final target in targets) ...[
        100,
        -100,
        ...List.filled(samplesPerTarget - 2, target),
      ],
    ];
    expect(scoreMotionRun(targets, samples), 1000);
  });
}
