// ignore: deprecated_member_use
import 'package:flutter/foundation.dart';

/// Goal-aware live coaching: the model reports what it sees; this class
/// alone decides whether the user is on track, off track or finished, and
/// what (if anything) is said.
///
/// Rules it enforces regardless of what the model claims:
/// * An observation counts only if it answers the check that is currently
///   open, for the current goal, on a fresh frame. Anything else is
///   discarded, so old frames cannot advance a new goal.
/// * Completion needs the goal met with the app's own screen open (not just
///   its icon) on two consecutive fresh checks.
/// * A correction needs the conflict seen on two consecutive fresh checks,
///   and is not repeated for the same conflict within a cooldown.
/// * An unreadable view asks for a clearer one, again only after two checks
///   and with a cooldown.

enum CoachStatus {
  idle,
  observing,
  onTrack,
  wrongAction,
  insufficientView,
  completed,
}

extension CoachStatusLabel on CoachStatus {
  String get label => switch (this) {
    CoachStatus.idle => 'No goal',
    CoachStatus.observing => 'Observing',
    CoachStatus.onTrack => 'On track',
    CoachStatus.wrongAction => 'Wrong action',
    CoachStatus.insufficientView => 'Can’t see clearly',
    CoachStatus.completed => 'Completed',
  };
}

enum ViewQuality { clear, unclear, blocked }

/// What the visible screen shows as evidence.
enum ScreenEvidence {
  /// The app's own interface fills the screen.
  appOpen,

  /// The app's icon or name is visible, but the app itself is not open.
  iconOnly,

  /// A home screen, launcher or app switcher.
  launcher,

  other,
}

@immutable
class Observation {
  const Observation({
    required this.view,
    this.screen = '',
    this.foregroundApp,
    this.evidence = ScreenEvidence.other,
    this.goalMet = false,
    this.stepMet = false,
    this.conflictsGoal = false,
    this.conflictReason,
    this.nextInstruction,
    this.nextExpected,
  });

  final ViewQuality view;
  final String screen;
  final String? foregroundApp;
  final ScreenEvidence evidence;
  final bool goalMet;
  final bool stepMet;
  final bool conflictsGoal;
  final String? conflictReason;
  final String? nextInstruction;
  final String? nextExpected;

  /// Reads the model's report_observation arguments. Unknown or missing
  /// values fall to the cautious side.
  factory Observation.fromArgs(Map<String, dynamic> args) {
    String? text(String key) {
      final value = args[key];
      if (value is! String) return null;
      final trimmed = value.trim();
      return trimmed.isEmpty || trimmed.toLowerCase() == 'none'
          ? null
          : trimmed;
    }

    bool flag(String key) => args[key] == true;

    return Observation(
      view: switch (text('view_quality')) {
        'clear' => ViewQuality.clear,
        'blocked' => ViewQuality.blocked,
        _ => ViewQuality.unclear,
      },
      screen: text('screen_summary') ?? '',
      foregroundApp: text('foreground_app'),
      evidence: switch (text('evidence')) {
        'app_open' => ScreenEvidence.appOpen,
        'icon_only' => ScreenEvidence.iconOnly,
        'launcher' => ScreenEvidence.launcher,
        _ => ScreenEvidence.other,
      },
      goalMet: flag('goal_met'),
      stepMet: flag('step_met'),
      conflictsGoal: flag('conflicts_goal'),
      conflictReason: text('conflict_reason'),
      nextInstruction: text('next_instruction'),
      nextExpected: text('next_expected'),
    );
  }
}

/// What the app should do after an observation.
@immutable
class CoachDirective {
  const CoachDirective({this.say, this.interrupt = false});

  /// A sentence to speak, or null to stay silent.
  final String? say;

  /// Stop whatever is being said now first: it is out of date.
  final bool interrupt;

  static const silent = CoachDirective();
}

@immutable
class CoachRecord {
  const CoachRecord({
    required this.checkId,
    required this.frameId,
    required this.frameAt,
    required this.observation,
  });

  final int checkId;
  final int frameId;
  final DateTime frameAt;
  final Observation observation;
}

class _OpenCheck {
  _OpenCheck(this.id, this.epoch, this.frameId, this.frameAt, this.sentAt);
  final int id;
  final int epoch;
  final int frameId;
  final DateTime frameAt;
  final DateTime sentAt;
}

class CoachingController extends ChangeNotifier {
  CoachingController({
    this.confirmations = 2,
    this.frameMaxAge = const Duration(seconds: 6),
    this.checkTimeout = const Duration(seconds: 12),
    this.correctionCooldown = const Duration(seconds: 12),
    this.viewCooldown = const Duration(seconds: 10),
  });

  final int confirmations;
  final Duration frameMaxAge;
  final Duration checkTimeout;
  final Duration correctionCooldown;
  final Duration viewCooldown;

  String? _goal;
  String? _instruction;
  String? _expected;
  CoachStatus _status = CoachStatus.idle;
  CoachRecord? _latest;
  int _epoch = 0;
  int _nextCheck = 0;
  _OpenCheck? _open;
  int? _lastAcceptedFrame;

  int _doneStreak = 0;
  int _wrongStreak = 0;
  String? _wrongKey;
  int _unclearStreak = 0;
  DateTime? _lastCorrection;
  String? _lastCorrectionKey;
  DateTime? _lastViewRequest;

  String? get goal => _goal;
  String? get instruction => _instruction;
  String? get expected => _expected;
  CoachStatus get status => _status;
  CoachRecord? get latest => _latest;
  int get epoch => _epoch;
  bool get hasOpenCheck => _open != null;
  int? get pendingCheckId => _open?.id;
  bool get isActive => _goal != null && _status != CoachStatus.completed;

  /// Sets a new goal. Everything observed for an earlier goal is dropped.
  CoachDirective setGoal(
    String goal, {
    String? instruction,
    String? expected,
  }) {
    final trimmed = goal.trim();
    if (trimmed.isEmpty) return CoachDirective.silent;
    _reset();
    _goal = trimmed;
    _instruction = _clean(instruction);
    _expected = _clean(expected);
    _status = CoachStatus.observing;
    notifyListeners();
    return CoachDirective(say: _instruction, interrupt: true);
  }

  /// Drops the goal and anything pending.
  void clearGoal() {
    _reset();
    _goal = null;
    _instruction = null;
    _expected = null;
    _status = CoachStatus.idle;
    notifyListeners();
  }

  /// The input changed (camera ↔ screen, or the view was paused): pending
  /// checks and evidence streaks are no longer about what is in view.
  void invalidateObservations() {
    _epoch++;
    _open = null;
    _latest = null;
    _lastAcceptedFrame = null;
    _doneStreak = 0;
    _wrongStreak = 0;
    _unclearStreak = 0;
    if (_goal != null && _status != CoachStatus.completed) {
      _status = CoachStatus.observing;
    }
    notifyListeners();
  }

  /// Opens a check on a frame that has just been sent. Returns its id, or
  /// null if no check should run now.
  int? beginCheck({
    required int frameId,
    required DateTime frameAt,
    required DateTime now,
  }) {
    if (!isActive) return null;
    if (frameAt.isAfter(now) || now.difference(frameAt) > frameMaxAge) {
      return null;
    }
    if (_lastAcceptedFrame != null && frameId <= _lastAcceptedFrame!) {
      return null;
    }
    final open = _open;
    if (open != null && now.difference(open.sentAt) < checkTimeout) {
      return null;
    }
    final id = ++_nextCheck;
    _open = _OpenCheck(id, _epoch, frameId, frameAt, now);
    return id;
  }

  /// Ends an open check without a usable answer (timeout, cancellation).
  void abandonCheck(int checkId) {
    if (_open?.id == checkId) _open = null;
  }

  /// Applies the model's report. Returns null when it was discarded.
  CoachDirective? apply(int checkId, Observation o, DateTime now) {
    final open = _open;
    if (open == null || open.id != checkId || open.epoch != _epoch) {
      return null;
    }
    _open = null;
    if (!isActive) return null;
    if (now.difference(open.frameAt) > frameMaxAge) return null;
    _lastAcceptedFrame = open.frameId;

    _latest = CoachRecord(
      checkId: checkId,
      frameId: open.frameId,
      frameAt: open.frameAt,
      observation: o,
    );
    final directive = _decide(o, now);
    notifyListeners();
    return directive;
  }

  CoachDirective _decide(Observation o, DateTime now) {
    final previous = _status;

    if (o.view != ViewQuality.clear) {
      _doneStreak = 0;
      _wrongStreak = 0;
      _unclearStreak++;
      if (_unclearStreak < confirmations) return CoachDirective.silent;
      final cooled =
          _lastViewRequest == null ||
          now.difference(_lastViewRequest!) >= viewCooldown;
      _status = CoachStatus.insufficientView;
      if (previous != CoachStatus.insufficientView || cooled) {
        _lastViewRequest = now;
        return CoachDirective(
          say: o.view == ViewQuality.blocked
              ? 'Something is covering the screen. Move it so I can see the '
                    'whole screen.'
              : 'I can’t read the screen clearly. Hold the phone steady, a '
                    'little closer, facing the camera.',
        );
      }
      return CoachDirective.silent;
    }
    _unclearStreak = 0;

    // Completion: only the app's own screen counts, never its icon.
    // In the supported named-app workflow, the claimed foreground app must
    // agree with the requested target even if the model says goal_met=true.
    final target = RegExp(
      r'\b(?:open|launch)\s+(whatsapp|youtube)\b',
      caseSensitive: false,
    ).firstMatch(_goal!)?.group(1)?.toLowerCase();
    final foreground = o.foregroundApp?.trim().toLowerCase();
    final wrongApp =
        target != null &&
        foreground != null &&
        foreground != target &&
        o.evidence == ScreenEvidence.appOpen;
    final done =
        o.goalMet &&
        !o.conflictsGoal &&
        !wrongApp &&
        (target == null || foreground == target) &&
        o.evidence == ScreenEvidence.appOpen;
    if (done) {
      _wrongStreak = 0;
      _doneStreak++;
      if (_doneStreak >= confirmations) {
        _status = CoachStatus.completed;
        final app = o.foregroundApp;
        return CoachDirective(
          say: app == null
              ? 'That’s done: the screen shows the goal is complete.'
              : 'That’s done. $app is open.',
          interrupt: true,
        );
      }
      _status = CoachStatus.onTrack;
      return CoachDirective.silent;
    }
    _doneStreak = 0;

    if (o.conflictsGoal || wrongApp) {
      final key = (o.foregroundApp ?? o.conflictReason ?? 'conflict')
          .toLowerCase();
      _wrongStreak = key == _wrongKey ? _wrongStreak + 1 : 1;
      _wrongKey = key;
      if (_wrongStreak < confirmations) return CoachDirective.silent;
      _status = CoachStatus.wrongAction;
      final repeat =
          _lastCorrectionKey == key &&
          _lastCorrection != null &&
          now.difference(_lastCorrection!) < correctionCooldown;
      if (repeat) return CoachDirective.silent;
      _lastCorrection = now;
      _lastCorrectionKey = key;
      final what = o.foregroundApp != null
          ? 'You opened ${o.foregroundApp}.'
          : (o.conflictReason != null
                ? _sentence(o.conflictReason!)
                : 'That isn’t the step we need.');
      return CoachDirective(
        say: '$what Go back — we’re trying to ${_goalPhrase()}.',
        interrupt: true,
      );
    }
    _wrongStreak = 0;
    _wrongKey = null;

    _status = CoachStatus.onTrack;
    final next = _clean(o.nextInstruction);
    final instructionChanged =
        next != null &&
        next != _instruction &&
        (o.stepMet || _instruction == null);
    if (instructionChanged) {
      _instruction = next;
      _expected = _clean(o.nextExpected);
    }
    if (previous == CoachStatus.wrongAction) {
      // Recovered: whatever correction is still playing is out of date.
      return CoachDirective(
        say: _instruction == null ? 'Good.' : 'Good. $_instruction',
        interrupt: true,
      );
    }
    if (instructionChanged) return CoachDirective(say: _instruction);
    return CoachDirective.silent;
  }

  String _goalPhrase() {
    final goal = _goal!;
    final lower = goal.toLowerCase();
    for (final lead in const ['guide me to ', 'help me ', 'help me to ']) {
      if (lower.startsWith(lead)) return goal.substring(lead.length);
    }
    return goal[0].toLowerCase() + goal.substring(1);
  }

  void _reset() {
    _epoch++;
    _open = null;
    _latest = null;
    _lastAcceptedFrame = null;
    _doneStreak = 0;
    _wrongStreak = 0;
    _wrongKey = null;
    _unclearStreak = 0;
    _lastCorrection = null;
    _lastCorrectionKey = null;
    _lastViewRequest = null;
  }
}

String? _clean(String? value) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}

String _sentence(String text) {
  final trimmed = text.trim();
  return trimmed.endsWith('.') ? trimmed : '$trimmed.';
}
