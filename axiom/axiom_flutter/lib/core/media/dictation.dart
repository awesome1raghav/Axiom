import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_to_text.dart';

enum DictationPhase { idle, opening, listening, finishing }

class Dictation extends ChangeNotifier {
  Dictation(this._speech);

  final SpeechToText _speech;
  DictationPhase phase = DictationPhase.idle;
  String text = '';
  String? message;
  int _generation = 0;
  bool _disposed = false;
  Timer? _finishFallback;

  bool get active => phase != DictationPhase.idle;

  Future<void> start() async {
    if (active || _disposed) return;
    final generation = ++_generation;
    text = '';
    message = null;
    _setPhase(DictationPhase.opening);
    try {
      final available = await _speech.initialize(
        onStatus: _onStatus,
        onError: (error) {
          if (!active || _disposed) return;
          message = switch (error.errorMsg) {
            'error_permission' || 'error_not_allowed' || 'not-allowed' =>
              'Allow the microphone in your device or browser settings.',
            'error_no_match' || 'error_speech_timeout' || 'no-speech' =>
              'No speech was detected. Try again or type your question.',
            _ =>
              'The speech service is unavailable. You can type your question.',
          };
          _setPhase(DictationPhase.idle);
        },
      );
      if (_disposed || generation != _generation || !active) return;
      if (!available) {
        message =
            'Dictation needs microphone permission and a supported speech service.';
        _setPhase(DictationPhase.idle);
        return;
      }
      await _speech.listen(
        onResult: (result) {
          if (_disposed || generation != _generation || !active) return;
          text = result.recognizedWords;
          notifyListeners();
        },
        listenOptions: SpeechListenOptions(
          listenMode: ListenMode.dictation,
          cancelOnError: true,
          partialResults: true,
          listenFor: const Duration(seconds: 30),
          pauseFor: const Duration(seconds: 4),
        ),
      );
    } on Exception {
      if (_disposed || generation != _generation) return;
      message = 'Could not start dictation. You can still type your question.';
      _setPhase(DictationPhase.idle);
    }
  }

  void _onStatus(String status) {
    if (!active || _disposed) return;
    switch (status) {
      case SpeechToText.listeningStatus:
        if (phase == DictationPhase.opening) {
          _setPhase(DictationPhase.listening);
        }
      case SpeechToText.notListeningStatus:
        _setPhase(DictationPhase.finishing);
        _finishFallback?.cancel();
        _finishFallback = Timer(const Duration(seconds: 3), _complete);
      case SpeechToText.doneStatus:
        _complete();
    }
  }

  void _complete() {
    if (_disposed || !active) return;
    if (text.trim().isEmpty) {
      message ??= 'No words were recognized. Try again or type your question.';
    }
    _setPhase(DictationPhase.idle);
  }

  Future<void> stop() async {
    if (phase != DictationPhase.listening) return;
    _setPhase(DictationPhase.finishing);
    _finishFallback = Timer(const Duration(seconds: 3), _complete);
    try {
      await _speech.stop();
    } on Exception {
      await cancel(clear: false);
    }
  }

  Future<void> cancel({bool clear = true}) async {
    final wasActive = active;
    _generation++;
    if (clear) {
      text = '';
      message = null;
    }
    if (!_disposed) _setPhase(DictationPhase.idle);
    if (!wasActive) return;
    try {
      await _speech.cancel();
    } on Exception {
      // The browser or OS can close input before the route is dismissed.
    }
  }

  void _setPhase(DictationPhase value) {
    if (value == DictationPhase.idle) {
      _finishFallback?.cancel();
      _finishFallback = null;
    }
    phase = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _finishFallback?.cancel();
    unawaited(cancel());
    super.dispose();
  }
}
