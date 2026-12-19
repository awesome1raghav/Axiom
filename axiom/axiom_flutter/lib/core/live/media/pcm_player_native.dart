import 'dart:typed_data';

import 'package:flutter_pcm_sound/flutter_pcm_sound.dart';

import 'pcm_player.dart';

PcmPlayer createPlayer(int sampleRate) => _NativePcmPlayer(sampleRate);

class _NativePcmPlayer implements PcmPlayer {
  _NativePcmPlayer(this.sampleRate);

  final int sampleRate;
  bool _ready = false;
  DateTime _playingUntil = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  Future<void> prepare() async {
    if (_ready) return;
    await FlutterPcmSound.setup(sampleRate: sampleRate, channelCount: 1);
    await FlutterPcmSound.setFeedThreshold(sampleRate ~/ 10);
    _ready = true;
  }

  @override
  void add(Uint8List pcm16le) {
    if (!_ready || pcm16le.isEmpty) return;
    final samples = pcm16le.lengthInBytes ~/ 2;
    final now = DateTime.now();
    final start = _playingUntil.isAfter(now) ? _playingUntil : now;
    _playingUntil = start.add(
      Duration(microseconds: samples * 1000000 ~/ sampleRate),
    );
    FlutterPcmSound.feed(
      PcmArrayInt16(bytes: ByteData.sublistView(pcm16le)),
    );
  }

  @override
  Future<void> clear() async {
    _playingUntil = DateTime.fromMillisecondsSinceEpoch(0);
    if (!_ready) return;
    // The plugin has no flush, so the stream is torn down and rebuilt.
    await FlutterPcmSound.release();
    _ready = false;
    await prepare();
  }

  @override
  bool get isPlaying => _playingUntil.isAfter(DateTime.now());

  @override
  Future<void> close() async {
    _playingUntil = DateTime.fromMillisecondsSinceEpoch(0);
    if (!_ready) return;
    _ready = false;
    await FlutterPcmSound.release();
  }
}
