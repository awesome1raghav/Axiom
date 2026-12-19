import 'package:camera/camera.dart';
import 'package:flutter/widgets.dart';

import '../domain/domain.dart';
import '../ports/ports.dart';
import 'photo_cache.dart';
import 'release_capture.dart';

class DeviceCapture implements LiveCapturePort {
  DeviceCapture(this.photos);

  final PhotoCache photos;
  CameraController? _controller;
  int _generation = 0;
  Future<void>? _closing;

  @override
  CapabilityState get state => _controller?.value.isInitialized == true
      ? CapabilityState.ready
      : CapabilityState.needsPermission;

  @override
  Future<CapabilityState> requestPermission() async {
    await close();
    final generation = _generation;
    try {
      final devices = await availableCameras();
      if (generation != _generation || devices.isEmpty) {
        return CapabilityState.unavailable;
      }
      final lens = devices
          .where((device) => device.lensDirection == CameraLensDirection.back)
          .firstOrNull;
      final controller = CameraController(
        lens ?? devices.first,
        ResolutionPreset.medium,
        enableAudio: false,
      );
      _controller = controller;
      await controller.initialize();
      return generation == _generation
          ? CapabilityState.ready
          : CapabilityState.unavailable;
    } on CameraException catch (error) {
      if (generation == _generation) await close();
      if (const {
        'CameraAccessDenied',
        'CameraAccessDeniedWithoutPrompt',
        'CameraAccessRestricted',
        'NotAllowedError',
        'PermissionDeniedError',
      }.contains(error.code)) {
        return CapabilityState.needsPermission;
      }
      return CapabilityState.unavailable;
    }
  }

  @override
  Widget preview() {
    final controller = _controller;
    return controller != null && controller.value.isInitialized
        ? CameraPreview(controller)
        : const SizedBox.shrink();
  }

  @override
  Future<CaptureRecord> capture({required String sessionId}) async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      throw const AxiomFailure('Open the camera before taking a photograph.');
    }
    try {
      final file = await controller.takePicture();
      try {
        final bytes = await file.readAsBytes();
        if (!identical(controller, _controller)) {
          throw const AxiomFailure(
            'The camera closed before the photo was ready.',
          );
        }
        final now = DateTime.now();
        final id = 'photo-${now.microsecondsSinceEpoch}';
        photos.keep(id, bytes);
        return CaptureRecord(
          id: id,
          sessionId: sessionId,
          origin: CaptureOrigin.camera,
          capturedAt: now,
        );
      } finally {
        await releaseCapture(file.path);
      }
    } on CameraException {
      throw const AxiomFailure(
        'The camera could not take a photo. Reopen it and try again.',
      );
    }
  }

  @override
  Future<void> close() async {
    _generation++;
    final controller = _controller;
    _controller = null;
    final pending = _closing;
    if (pending != null) await pending;
    if (controller == null) return;
    final closing = _disposeController(controller);
    _closing = closing;
    try {
      await closing;
    } finally {
      if (identical(_closing, closing)) _closing = null;
    }
  }

  Future<void> _disposeController(CameraController controller) async {
    try {
      await controller.dispose();
    } on CameraException {
      // The camera service may already have been closed by the platform.
    }
  }
}
