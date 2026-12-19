import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import 'pcm_player.dart';

PcmPlayer createPlayer(int sampleRate) => _WebPcmPlayer(sampleRate);

/// Schedules each chunk back to back on the Web Audio clock, so playback is
/// gapless, and keeps every source so an interruption can stop them all.
class _WebPcmPlayer implements PcmPlayer {
  _WebPcmPlayer(this.sampleRate);

  final int sampleRate;
  web.AudioContext? _context;
  double _nextTime = 0;
  final List<web.AudioBufferSourceNode> _sources = [];

  @override
  Future<void> prepare() async {
    final context = _context ??= web.AudioContext(
      web.AudioContextOptions(sampleRate: sampleRate.toDouble()),
    );
    if (context.state == 'suspended') await context.resume().toDart;
  }

  @override
  void add(Uint8List pcm16le) {
    final context = _context;
    if (context == null || pcm16le.lengthInBytes < 2) return;
    final view = ByteData.sublistView(pcm16le);
    final count = pcm16le.lengthInBytes ~/ 2;
    final samples = Float32List(count);
    for (var i = 0; i < count; i++) {
      samples[i] = view.getInt16(i * 2, Endian.little) / 32768.0;
    }
    final buffer = context.createBuffer(1, count, sampleRate.toDouble());
    buffer.copyToChannel(samples.toJS, 0);

    final source = context.createBufferSource()
      ..buffer = buffer
      ..connect(context.destination);
    final now = context.currentTime;
    if (_nextTime < now) _nextTime = now;
    source.start(_nextTime);
    _nextTime += buffer.duration;
    _sources.add(source);
    source.onended = (web.Event _) {
      _sources.remove(source);
    }.toJS;
  }

  @override
  Future<void> clear() async {
    for (final source in List.of(_sources)) {
      try {
        source.stop();
      } catch (_) {
        // Already finished.
      }
    }
    _sources.clear();
    _nextTime = _context?.currentTime ?? 0;
  }

  @override
  bool get isPlaying {
    final context = _context;
    return context != null && _nextTime > context.currentTime;
  }

  @override
  Future<void> close() async {
    await clear();
    final context = _context;
    _context = null;
    if (context != null) await context.close().toDart;
  }
}
