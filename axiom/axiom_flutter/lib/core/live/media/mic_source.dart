import 'dart:typed_data';

import 'package:record/record.dart';

/// Microphone audio for the live model: 16 kHz, 16-bit, mono PCM.
abstract interface class MicSource {
  Future<bool> requestPermission();
  Future<Stream<Uint8List>> start();
  Future<void> stop();
  Future<void> dispose();
}

class RecordMicSource implements MicSource {
  final AudioRecorder _recorder = AudioRecorder();

  static const int sampleRate = 16000;

  @override
  Future<bool> requestPermission() => _recorder.hasPermission();

  @override
  Future<Stream<Uint8List>> start() => _recorder.startStream(
    const RecordConfig(
      encoder: AudioEncoder.pcm16bits,
      sampleRate: sampleRate,
      numChannels: 1,
      // Without echo cancellation the model hears its own voice from the
      // speaker and interrupts itself.
      echoCancel: true,
      noiseSuppress: true,
      autoGain: true,
    ),
  );

  @override
  Future<void> stop() async {
    if (await _recorder.isRecording()) await _recorder.stop();
  }

  @override
  Future<void> dispose() => _recorder.dispose();
}
