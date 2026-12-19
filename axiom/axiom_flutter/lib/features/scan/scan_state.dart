import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/domain/domain.dart';
import '../../core/ports/ports.dart';
import '../../core/providers.dart';

enum ScanPhase {
  /// Before anything is started: what the camera is for and what it does
  /// with what it sees.
  explain,
  initializing,

  /// A real preview is running.
  live,

  /// A frame is held, waiting to be reviewed.
  captured,

  /// No camera in this build, or none on this device.
  unavailable,

  /// The person said no, or the system did.
  denied,
  error,
}

class ScanState {
  const ScanState({
    required this.phase,
    this.capture,
    this.message,
    this.cameraState = CapabilityState.notBuilt,
  });

  final ScanPhase phase;
  final CaptureRecord? capture;
  final String? message;
  final CapabilityState cameraState;

  bool get hasCapture => capture != null;

  ScanState copyWith({
    ScanPhase? phase,
    CaptureRecord? capture,
    bool clearCapture = false,
    String? message,
    bool clearMessage = false,
    CapabilityState? cameraState,
  }) {
    return ScanState(
      phase: phase ?? this.phase,
      capture: clearCapture ? null : (capture ?? this.capture),
      message: clearMessage ? null : (message ?? this.message),
      cameraState: cameraState ?? this.cameraState,
    );
  }
}

/// Drives F02–F04: the camera, the held frame, and what becomes of it.
///
class ScanController extends Notifier<ScanState> {
  @override
  ScanState build() => const ScanState(phase: ScanPhase.explain);

  CapturePort get _camera => ref.read(capturePortProvider);
  CapturePort get _sample => ref.read(sampleCapturePortProvider);
  int _operation = 0;
  bool _takingPhoto = false;

  LiveCapturePort? get _liveCamera {
    final camera = _camera;
    return camera is LiveCapturePort ? camera : null;
  }

  void begin() {
    final available = _camera.state;
    state = ScanState(
      phase: switch (available) {
        CapabilityState.ready => ScanPhase.live,
        CapabilityState.needsPermission => ScanPhase.explain,
        _ => ScanPhase.unavailable,
      },
      cameraState: available,
      message: switch (available) {
        CapabilityState.notBuilt =>
          'This build has no camera adapter, so nothing can be photographed. '
              'You can still walk the whole journey with a sample capture, or '
              'pick the object from the library yourself.',
        CapabilityState.unavailable =>
          'No camera is reachable on this device right now.',
        CapabilityState.needsPermission =>
          'AXIOM needs the camera to photograph what is in front of you.',
        _ => null,
      },
    );
  }

  Future<void> requestPermission() async {
    if (state.phase == ScanPhase.initializing) return;
    final operation = ++_operation;
    state = state.copyWith(phase: ScanPhase.initializing, clearMessage: true);
    try {
      final result = await _camera.requestPermission();
      if (!ref.mounted || operation != _operation) return;
      state = ScanState(
        cameraState: result,
        phase: switch (result) {
          CapabilityState.ready => ScanPhase.live,
          CapabilityState.needsPermission => ScanPhase.denied,
          _ => ScanPhase.unavailable,
        },
        message: switch (result) {
          CapabilityState.needsPermission =>
            'Allow camera access in your device or browser settings, then try again.',
          CapabilityState.unavailable =>
            'AXIOM could not open a camera on this device. Check its connection and try again.',
          _ => null,
        },
      );
    } on Exception {
      if (!ref.mounted || operation != _operation) return;
      suspend(
        message:
            'The camera could not start. Try again or use a sample capture.',
      );
    }
  }

  Future<void> capture({bool useSample = false}) async {
    if (_takingPhoto) return;
    _takingPhoto = true;
    final operation = _operation;
    final photos = ref.read(photoCacheProvider);
    final live = _liveCamera;
    final port = useSample ? _sample : _camera;
    try {
      final record = await port.capture(sessionId: 'pending');
      await live?.close();
      if (!ref.mounted || operation != _operation) {
        photos.discard(record.id);
        return;
      }
      state = state.copyWith(
        phase: ScanPhase.captured,
        capture: record,
        clearMessage: true,
      );
    } on Exception catch (error) {
      await live?.close();
      if (!ref.mounted || operation != _operation) return;
      state = state.copyWith(
        phase: ScanPhase.error,
        message: error is AxiomFailure
            ? error.message
            : 'The camera could not keep this photo. Try again.',
      );
    } finally {
      _takingPhoto = false;
    }
  }

  /// Throws the held frame away and returns to the preview.
  void retake() {
    reset();
    begin();
    if (_liveCamera != null) unawaited(requestPermission());
  }

  void suspend({String? message}) {
    _operation++;
    final camera = _liveCamera;
    if (camera != null) unawaited(camera.close());
    state = ScanState(
      phase: ScanPhase.explain,
      cameraState: CapabilityState.needsPermission,
      message: message ?? 'The camera is paused. Open it again to continue.',
    );
  }

  void reset({bool keepPhoto = false}) {
    if (!ref.mounted) return;
    _operation++;
    final camera = _liveCamera;
    if (camera != null) unawaited(camera.close());
    final capture = state.capture;
    if (!keepPhoto && capture != null) {
      ref.read(photoCacheProvider).discard(capture.id);
    }
    state = const ScanState(phase: ScanPhase.explain);
  }
}

final scanControllerProvider = NotifierProvider<ScanController, ScanState>(
  ScanController.new,
);
