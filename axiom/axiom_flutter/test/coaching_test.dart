import 'package:axiom/core/live/coaching.dart';
import 'package:flutter_test/flutter_test.dart';

// Simulated observations fed to the real controller. These prove the
// application's rules; they do not show a model producing the reports.

final t0 = DateTime(2026, 12, 20, 10);

const youtube = Observation(
  view: ViewQuality.clear,
  screen: 'YouTube home feed',
  foregroundApp: 'YouTube',
  evidence: ScreenEvidence.appOpen,
  conflictsGoal: true,
  conflictReason: 'YouTube is open, not WhatsApp',
);
const whatsapp = Observation(
  view: ViewQuality.clear,
  screen: 'WhatsApp chat list',
  foregroundApp: 'WhatsApp',
  evidence: ScreenEvidence.appOpen,
  goalMet: true,
);
const iconOnly = Observation(
  view: ViewQuality.clear,
  screen: 'Home screen with a WhatsApp icon',
  evidence: ScreenEvidence.iconOnly,
  goalMet: true, // a careless model claim the app must not trust
  nextInstruction: 'Tap the green WhatsApp icon.',
);
const home = Observation(
  view: ViewQuality.clear,
  screen: 'Home screen',
  evidence: ScreenEvidence.launcher,
  nextInstruction: 'Tap the green WhatsApp icon.',
);
const blurred = Observation(view: ViewQuality.unclear);

void main() {
  late CoachingController coach;
  late DateTime now;
  var frame = 0;

  CoachDirective? observe(
    Observation o, {
    Duration step = const Duration(seconds: 3),
  }) {
    now = now.add(step);
    final id = coach.beginCheck(frameId: ++frame, frameAt: now, now: now)!;
    return coach.apply(id, o, now.add(const Duration(milliseconds: 800)));
  }

  setUp(() {
    coach = CoachingController();
    now = t0;
    coach.setGoal('open WhatsApp');
  });

  test('goal set: observing, with no step invented by the app', () {
    expect(coach.status, CoachStatus.observing);
    expect(coach.instruction, isNull);
  });

  test('first clear view supplies the instruction, which is spoken', () {
    final d = observe(home)!;
    expect(coach.status, CoachStatus.onTrack);
    expect(coach.instruction, 'Tap the green WhatsApp icon.');
    expect(d.say, 'Tap the green WhatsApp icon.');
  });

  test('YouTube opens: one frame is not enough, two give a correction', () {
    observe(home);
    expect(observe(youtube)!.say, isNull);
    final d = observe(youtube)!;
    expect(coach.status, CoachStatus.wrongAction);
    expect(
      d.say,
      'You opened YouTube. Go back — we’re trying to open WhatsApp.',
    );
    expect(d.interrupt, isTrue);
  });

  test('the same correction is not repeated every frame', () {
    observe(youtube);
    expect(observe(youtube)!.say, isNotNull);
    expect(observe(youtube)!.say, isNull);
    expect(observe(youtube)!.say, isNull);
    // After the cooldown it may be said once more.
    expect(observe(youtube, step: const Duration(seconds: 13))!.say, isNotNull);
  });

  test('going back stops the outdated correction and restates the step', () {
    observe(home);
    observe(youtube);
    observe(youtube);
    final d = observe(home)!;
    expect(coach.status, CoachStatus.onTrack);
    expect(d.interrupt, isTrue);
    expect(d.say, 'Good. Tap the green WhatsApp icon.');
  });

  test('WhatsApp open on two fresh checks completes the goal', () {
    expect(observe(whatsapp)!.say, isNull);
    expect(coach.status, CoachStatus.onTrack);
    final d = observe(whatsapp)!;
    expect(coach.status, CoachStatus.completed);
    expect(d.say, 'That’s done. WhatsApp is open.');
    expect(coach.beginCheck(frameId: 99, frameAt: now, now: now), isNull);
  });

  test('only the WhatsApp icon visible never completes', () {
    for (var i = 0; i < 5; i++) {
      observe(iconOnly);
    }
    expect(coach.status, CoachStatus.onTrack);
  });

  test('a blurred view asks for a clearer one, once per cooldown', () {
    expect(observe(blurred)!.say, isNull);
    final d = observe(blurred)!;
    expect(coach.status, CoachStatus.insufficientView);
    expect(d.say, contains('can’t read the screen'));
    expect(observe(blurred)!.say, isNull);
  });

  test('a blurred frame between two WhatsApp frames resets confirmation', () {
    observe(whatsapp);
    observe(blurred);
    observe(whatsapp);
    expect(coach.status, isNot(CoachStatus.completed));
  });

  test('a new goal discards the check opened for the old one', () {
    now = now.add(const Duration(seconds: 3));
    final old = coach.beginCheck(frameId: 1, frameAt: now, now: now)!;
    coach.setGoal('open YouTube');
    expect(coach.apply(old, youtube, now), isNull);
    expect(coach.latest, isNull);
    expect(coach.status, CoachStatus.observing);
  });

  test('old confirmations cannot complete a new goal', () {
    observe(whatsapp);
    coach.setGoal('open WhatsApp');
    observe(whatsapp);
    expect(coach.status, isNot(CoachStatus.completed));
  });

  test('changing the input source drops pending checks and streaks', () {
    observe(youtube);
    now = now.add(const Duration(seconds: 3));
    final pending = coach.beginCheck(frameId: 50, frameAt: now, now: now)!;
    coach.invalidateObservations();
    expect(coach.apply(pending, youtube, now), isNull);
    expect(observe(youtube)!.say, isNull, reason: 'streak restarted');
  });

  test('a stale frame is discarded', () {
    now = now.add(const Duration(seconds: 3));
    final id = coach.beginCheck(frameId: 7, frameAt: now, now: now)!;
    expect(
      coach.apply(id, whatsapp, now.add(const Duration(seconds: 7))),
      isNull,
    );
  });

  test('only one check is open at a time', () {
    expect(coach.beginCheck(frameId: 1, frameAt: now, now: now), isNotNull);
    expect(coach.beginCheck(frameId: 2, frameAt: now, now: now), isNull);
  });

  test('model arguments parse to the cautious side', () {
    final o = Observation.fromArgs({'goal_met': 'yes', 'evidence': 'maybe'});
    expect(o.view, ViewQuality.unclear);
    expect(o.goalMet, isFalse);
    expect(o.evidence, ScreenEvidence.other);
    final full = Observation.fromArgs({
      'view_quality': 'clear',
      'foreground_app': 'WhatsApp',
      'evidence': 'app_open',
      'goal_met': true,
    });
    expect(full.goalMet, isTrue);
    expect(full.evidence, ScreenEvidence.appOpen);
  });

  test('a contradictory goal-met claim cannot complete the wrong app', () {
    const contradictory = Observation(
      view: ViewQuality.clear,
      foregroundApp: 'YouTube',
      evidence: ScreenEvidence.appOpen,
      goalMet: true,
      conflictsGoal: true,
    );
    observe(contradictory);
    observe(contradictory);
    expect(coach.status, CoachStatus.wrongAction);
  });

  test('opening another app cannot complete a named-app goal', () {
    const mistaken = Observation(
      view: ViewQuality.clear,
      foregroundApp: 'YouTube',
      evidence: ScreenEvidence.appOpen,
      goalMet: true,
    );
    observe(mistaken);
    observe(mistaken);
    expect(coach.status, isNot(CoachStatus.completed));
  });

  test('reusing the same frame cannot satisfy repeated confirmation', () {
    final first = coach.beginCheck(frameId: 1, frameAt: now, now: now)!;
    coach.apply(first, whatsapp, now);
    now = now.add(const Duration(seconds: 1));
    expect(coach.beginCheck(frameId: 1, frameAt: now, now: now), isNull);
    expect(coach.status, isNot(CoachStatus.completed));
  });
}
