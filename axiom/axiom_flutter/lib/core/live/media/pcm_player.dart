import 'dart:typed_data';

import 'pcm_player_native.dart'
    if (dart.library.js_interop) 'pcm_player_web.dart'
    as impl;

/// Plays the model's spoken reply: 16-bit little-endian mono PCM, arriving
/// in small chunks. Interruption must be able to silence it at once.
abstract interface class PcmPlayer {
  /// Call from a user gesture (the Start tap): browsers only allow audio to
  /// begin in response to one.
  Future<void> prepare();

  void add(Uint8List pcm16le);

  /// Drops everything queued and stops what is playing now.
  Future<void> clear();

  /// True while queued audio has not finished playing.
  bool get isPlaying;

  Future<void> close();
}

PcmPlayer createPcmPlayer({int sampleRate = 24000}) =>
    impl.createPlayer(sampleRate);
