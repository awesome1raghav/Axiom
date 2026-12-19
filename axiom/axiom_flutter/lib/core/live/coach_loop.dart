import 'dart:async';

import 'coaching.dart';
import 'live_voice.dart';

/// One frame from the active source, base64 encoded.
typedef CoachFrame = ({String data, String mimeType});
typedef FrameSource = Future<CoachFrame?> Function();

/// What the model is told about coaching, on top of the guidance rules.
const String coachingInstruction = '''

LIVE COACHING
The user may ask you to guide them to a goal on a device you can see, for
example "Guide me to open WhatsApp". The app tracks the goal and decides
progress; you report what you see.
- When the user states a goal, call set_goal with the goal, one short first
  instruction based on what is visible now, and the visible result that
  step should produce. Then say only what the tool response tells you to.
- When you receive a message starting with CHECK, call report_observation
  about the most recent video frame only, with the given check_id. Do not
  speak before calling it. After the response, say exactly its "say" text,
  or say nothing if it is empty.
- evidence is "app_open" only when the app's own interface fills the
  screen. An icon or label on a home screen or in a folder is "icon_only".
- goal_met is true only when the screen itself shows the goal achieved.
- conflicts_goal is true only when the visible screen shows the user moved
  away from the goal, such as a different app being open.
- view_quality is "unclear" if the screen is blurred, glared, cut off or
  too far away to read, and "blocked" if something covers it.
- Never guess the device model or anything that happened off screen.
- next_instruction is one short, concrete step based on what is visible.
''';

const List<Map<String, Object?>> coachingTools = [
  {
    'name': 'set_goal',
    'description':
        'Record the goal the user asked to be guided to. Call once when the '
        'user states or changes a goal.',
    'behavior': 'BLOCKING',
    'parameters': {
      'type': 'OBJECT',
      'properties': {
        'goal': {
          'type': 'STRING',
          'description': 'The goal in a few words, e.g. "open WhatsApp".',
        },
        'first_instruction': {
          'type': 'STRING',
          'description': 'One short step based on what is visible now.',
        },
        'expected_result': {
          'type': 'STRING',
          'description': 'What the screen should show after that step.',
        },
      },
      'required': ['goal'],
    },
  },
  {
    'name': 'report_observation',
    'description':
        'Report what the most recent video frame shows, for a CHECK message.',
    'behavior': 'BLOCKING',
    'parameters': {
      'type': 'OBJECT',
      'properties': {
        'check_id': {'type': 'INTEGER'},
        'view_quality': {
          'type': 'STRING',
          'enum': ['clear', 'unclear', 'blocked'],
        },
        'screen_summary': {
          'type': 'STRING',
          'description': 'A few words on what the screen shows.',
        },
        'foreground_app': {
          'type': 'STRING',
          'description':
              'The app whose interface is open, or "none" if no app is open.',
        },
        'evidence': {
          'type': 'STRING',
          'enum': ['app_open', 'icon_only', 'launcher', 'other'],
        },
        'goal_met': {'type': 'BOOLEAN'},
        'step_met': {'type': 'BOOLEAN'},
        'conflicts_goal': {'type': 'BOOLEAN'},
        'conflict_reason': {'type': 'STRING'},
        'next_instruction': {'type': 'STRING'},
        'next_expected': {'type': 'STRING'},
      },
      'required': [
        'check_id',
        'view_quality',
        'evidence',
        'goal_met',
        'conflicts_goal',
      ],
    },
  },
];

/// Drives active checking: the model does not speak just because frames
/// arrive (proactive video is off), so the app asks it to look.
///
/// Each check sends one fresh frame, holds further frames so that frame
/// stays the latest, then sends a CHECK turn. The model answers through
/// report_observation; [CoachingController] decides what is said.
class CoachLoop {
  CoachLoop({
    required this.coach,
    required this.voice,
    required this.grabFrame,
    this.interval = const Duration(milliseconds: 2500),
    this.settle = const Duration(milliseconds: 400),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final CoachingController coach;
  final LiveVoiceSession voice;
  FrameSource grabFrame;
  final Duration interval;
  final Duration settle;
  final DateTime Function() _clock;

  Timer? _timer;
  Timer? _checkTimeout;
  Timer? _firstCheck;
  bool _stopped = false;
  int _lifecycle = 0;
  bool _paused = false;
  bool _ticking = false;
  int _frameId = 0;

  /// The reason the last tick could not check, for the UI.
  String? lastProblem;
  int checksSent = 0;

  bool get paused => _paused;

  void start() {
    _stopped = false;
    _timer ??= Timer.periodic(interval, (_) => tick());
  }

  void stop() {
    _stopped = true;
    _lifecycle++;
    coach.invalidateObservations();
    _paused = false;
    voice.paused = false;
    _timer?.cancel();
    _timer = null;
    _checkTimeout?.cancel();
    _firstCheck?.cancel();
    voice.holdFrames = false;
  }

  void pause() {
    _lifecycle++;
    _checkTimeout?.cancel();
    _firstCheck?.cancel();
    _paused = true;
    voice.paused = true;
    coach.invalidateObservations();
    voice.holdFrames = false;
  }

  void resume() {
    _paused = false;
    voice.paused = false;
    coach.invalidateObservations();
  }

  /// The input changed: nothing observed so far applies to the new view.
  void changeSource(FrameSource source) {
    _lifecycle++;
    _checkTimeout?.cancel();
    _firstCheck?.cancel();
    grabFrame = source;
    coach.invalidateObservations();
    voice.holdFrames = false;
  }

  Future<void> tick() async {
    if (_stopped || _ticking || _paused || !coach.isActive) return;
    if (voice.status.value.phase != VoicePhase.live) return;
    if (coach.hasOpenCheck || voice.busy) return;
    _ticking = true;
    try {
      final epoch = coach.epoch;
      final lifecycle = _lifecycle;
      final frame = await grabFrame();
      if (frame == null) {
        lastProblem = 'No frame is available from the current source.';
        return;
      }
      if (epoch != coach.epoch ||
          lifecycle != _lifecycle ||
          _paused ||
          _stopped)
        return;
      final now = _clock();
      final frameId = ++_frameId;
      final checkId = coach.beginCheck(
        frameId: frameId,
        frameAt: now,
        now: now,
      );
      if (checkId == null) return;
      voice.holdFrames = true;
      if (!voice.sendFrameNow(frame.data, mimeType: frame.mimeType)) {
        coach.abandonCheck(checkId);
        voice.holdFrames = false;
        return;
      }
      await Future<void>.delayed(settle);
      if (epoch != coach.epoch ||
          lifecycle != _lifecycle ||
          _paused ||
          _stopped) {
        coach.abandonCheck(checkId);
        voice.holdFrames = false;
        return;
      }
      if (!voice.sendTurn(checkPrompt(checkId, frameId))) {
        coach.abandonCheck(checkId);
        voice.holdFrames = false;
        return;
      }
      checksSent++;
      lastProblem = null;
      _checkTimeout?.cancel();
      _checkTimeout = Timer(coach.checkTimeout, () {
        coach.abandonCheck(checkId);
        voice.holdFrames = false;
      });
    } catch (_) {
      lastProblem = 'The current view could not be captured. Try again.';
      final check = coach.pendingCheckId;
      if (check != null) coach.abandonCheck(check);
      voice.holdFrames = false;
    } finally {
      _ticking = false;
    }
  }

  String checkPrompt(int checkId, int frameId) =>
      'CHECK check_id=$checkId (frame $frameId). Look only at the most recent '
      'video frame. Goal: ${coach.goal}. Current instruction: '
      '${coach.instruction ?? 'none yet'}. Expected visible result: '
      '${coach.expected ?? 'not set'}. Call report_observation with '
      'check_id $checkId. Do not speak before calling it.';

  /// Answers the model's function calls.
  Future<Map<String, Object?>> handleTool(
    String name,
    Map<String, dynamic> args,
  ) async {
    if (_stopped) return _reply(null, accepted: false);
    switch (name) {
      case 'set_goal':
        final goal = args['goal'];
        if (goal is! String || goal.trim().isEmpty) {
          return _reply(null, accepted: false);
        }
        final directive = coach.setGoal(
          goal,
          instruction: args['first_instruction'] as String?,
          expected: args['expected_result'] as String?,
        );
        voice.holdFrames = false;
        // Look straight away rather than at the next tick.
        _checkTimeout?.cancel();
        _firstCheck?.cancel();
        _firstCheck = Timer(const Duration(milliseconds: 1500), tick);
        return _reply(directive);
      case 'report_observation':
        final raw = args['check_id'];
        final checkId = raw is int
            ? raw
            : (raw is num ? raw.toInt() : int.tryParse('$raw'));
        if (checkId == null || checkId != coach.pendingCheckId) {
          return _reply(null, accepted: false);
        }
        _checkTimeout?.cancel();
        voice.holdFrames = false;
        final directive = coach.apply(
          checkId,
          Observation.fromArgs(args),
          _clock(),
        );
        if (directive == null) return _reply(null, accepted: false);
        if (directive.interrupt && directive.say != null) {
          await voice.interruptSpeech(dropRest: false);
        }
        return _reply(directive);
      default:
        return {'error': 'Unknown function.'};
    }
  }

  Map<String, Object?> _reply(CoachDirective? d, {bool accepted = true}) {
    final say = accepted ? (d?.say ?? '') : '';
    return {
      'accepted': accepted,
      'status': coach.status.name,
      'say': say,
      'instruction': say.isEmpty
          ? 'Say nothing.'
          : 'Say exactly this and nothing else: $say',
    };
  }
}
