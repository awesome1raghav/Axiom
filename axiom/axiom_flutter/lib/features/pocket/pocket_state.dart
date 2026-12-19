import 'dart:async';

import 'package:axiom_client/axiom_client.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../../services/access_service.dart';

final scoreboardProvider = FutureProvider.autoDispose(
  (ref) => ref.watch(serverpodClientProvider).scoreboard.top(),
);

final motionInputProvider = Provider<Stream<double> Function()>(
  (ref) => () {
    return accelerometerEventStream(
      samplingPeriod: const Duration(milliseconds: 50),
    ).map((event) => -event.x / 9.80665);
  },
);

final pocketRunProvider = NotifierProvider.autoDispose<PocketRun, RunState>(
  PocketRun.new,
);

enum RunPhase { idle, connecting, playing, saving, saved, failed }

class RunState {
  const RunState(
    this.phase, {
    this.target = 0,
    this.position = 0,
    this.progress = 0,
    this.result,
    this.message,
    this.canRetrySave = false,
  });

  final RunPhase phase;
  final int target;
  final int position;
  final double progress;
  final MotionStanding? result;
  final String? message;
  final bool canRetrySave;
}

class PocketRun extends Notifier<RunState> {
  final _samples = <int>[];
  final _clock = Stopwatch();
  final _sampleAge = Stopwatch();
  StreamSubscription<double>? _sensor;
  Timer? _timer;
  MotionChallenge? _challenge;
  double? _tilt;
  int _operation = 0;

  @override
  RunState build() {
    ref.onDispose(_cancel);
    return const RunState(RunPhase.idle);
  }

  Future<void> start() async {
    if (state.phase == RunPhase.saving) return;
    _cancel();
    final operation = _operation;
    _samples.clear();
    _challenge = null;
    _tilt = null;
    state = const RunState(RunPhase.connecting);

    final firstSample = Completer<bool>();
    void sensorUnavailable() {
      if (operation != _operation) return;
      if (!firstSample.isCompleted) firstSample.complete(false);
      _fail('Motion input stopped. Keep the app open and try again.');
    }

    try {
      _sensor = ref
          .read(motionInputProvider)()
          .listen(
            (value) {
              if (operation != _operation || !value.isFinite) return;
              final old = _tilt;
              _tilt = old == null ? value : old * .60 + value * .40;
              _sampleAge
                ..reset()
                ..start();
              if (!firstSample.isCompleted) firstSample.complete(true);
            },
            onError: (Object _) => sensorUnavailable(),
            onDone: sensorUnavailable,
          );
      final available = await firstSample.future.timeout(
        const Duration(seconds: 2),
        onTimeout: () => false,
      );
      if (operation != _operation) return;
      if (!available) {
        _fail('This device did not provide an accelerometer reading.');
        return;
      }
      final challenge = await ref
          .read(serverpodClientProvider)
          .motion
          .start()
          .timeout(const Duration(seconds: 10));
      if (operation != _operation) return;
      _challenge = challenge;
      final sampleCount = challenge.targets.length * challenge.samplesPerTarget;
      final interval = Duration(milliseconds: challenge.sampleIntervalMs);
      state = RunState(RunPhase.playing, target: challenge.targets.first);

      _clock
        ..reset()
        ..start();
      _timer = Timer.periodic(interval, (timer) {
        if (_sampleAge.elapsedMilliseconds > 650 ||
            timer.tick != _samples.length + 1) {
          _fail('Motion input was interrupted. Start a fresh run.');
          return;
        }
        final position = (_tilt!.clamp(-1.0, 1.0) * 100).round();
        _samples.add(position);
        if (_samples.length == sampleCount) {
          _stopInput();
          unawaited(save());
          return;
        }
        state = RunState(
          RunPhase.playing,
          target:
              challenge.targets[_samples.length ~/ challenge.samplesPerTarget],
          position: position,
          progress: _samples.length / sampleCount,
        );
      });
    } on MotionRejected catch (error) {
      if (operation == _operation) _fail(error.message);
    } catch (_) {
      if (operation == _operation) {
        _fail('Could not start a run. Check your connection and try again.');
      }
    }
  }

  Future<void> save() async {
    final challenge = _challenge;
    if (challenge == null ||
        state.phase == RunPhase.saving ||
        _samples.length !=
            challenge.targets.length * challenge.samplesPerTarget) {
      return;
    }
    final operation = _operation;
    final minimumTime = Duration(
      milliseconds: _samples.length * challenge.sampleIntervalMs,
    );
    state = const RunState(RunPhase.saving, progress: 1);
    // Periodic timers can tick a little early on some platforms.
    if (_clock.elapsed < minimumTime) {
      await Future<void>.delayed(minimumTime - _clock.elapsed);
    }
    if (operation != _operation) return;
    try {
      final result = await ref
          .read(serverpodClientProvider)
          .motion
          .finish(challenge.runId, List.of(_samples))
          .timeout(const Duration(seconds: 12));
      if (operation != _operation) return;
      _clock.stop();
      state = RunState(RunPhase.saved, result: result, progress: 1);
      ref.invalidate(scoreboardProvider);
    } on MotionRejected catch (error) {
      if (operation == _operation) _fail(error.message);
    } catch (_) {
      if (operation != _operation) return;
      _clock.stop();
      state = const RunState(
        RunPhase.failed,
        message:
            'Could not confirm the saved result. Retry to check the same run.',
        canRetrySave: true,
      );
    }
  }

  void interrupt() {
    if (state.phase == RunPhase.connecting || state.phase == RunPhase.playing) {
      _fail('Run stopped. Start again when you are ready.');
    }
  }

  void _fail(String message) {
    _cancel();
    state = RunState(RunPhase.failed, message: message);
  }

  void _stopInput() {
    _timer?.cancel();
    _timer = null;
    final subscription = _sensor;
    _sensor = null;
    if (subscription != null) unawaited(subscription.cancel());
    _sampleAge.stop();
  }

  void _cancel() {
    _operation++;
    _stopInput();
    _clock.stop();
  }
}
