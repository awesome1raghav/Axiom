import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:axiom/core/live/live_voice.dart';
import 'package:axiom/core/live/media/mic_source.dart';
import 'package:axiom/core/live/media/pcm_player.dart';

class FakeTransport implements LiveTransport {
  FakeTransport(this.uri);
  final Uri uri;
  final incoming = StreamController<dynamic>();
  final sent = <Map<String, dynamic>>[];
  bool closed = false;
  @override
  int? closeCode;
  @override
  String? closeReason;

  @override
  Future<void> get ready async {}
  @override
  Stream<dynamic> get stream => incoming.stream;
  @override
  void send(String text) => sent.add(jsonDecode(text) as Map<String, dynamic>);
  @override
  Future<void> close() async => closed = true;

  void receive(Map<String, Object?> message) =>
      incoming.add(jsonEncode(message));

  Future<void> drop(int code, [String reason = '']) async {
    closeCode = code;
    closeReason = reason;
    await incoming.close();
  }

  List<Map<String, dynamic>> ofKind(String key) =>
      sent.where((m) => m.containsKey(key)).toList();
}

class FakeMic implements MicSource {
  bool allow = true;
  final chunks = StreamController<Uint8List>.broadcast();
  int starts = 0;
  int stops = 0;
  @override
  Future<bool> requestPermission() async => allow;
  @override
  Future<Stream<Uint8List>> start() async {
    starts++;
    return chunks.stream;
  }

  @override
  Future<void> stop() async => stops++;
  @override
  Future<void> dispose() async {}
}

class FakePlayer implements PcmPlayer {
  final played = <Uint8List>[];
  int clears = 0;
  @override
  Future<void> prepare() async {}
  @override
  void add(Uint8List pcm16le) => played.add(pcm16le);
  @override
  Future<void> clear() async => clears++;
  @override
  bool get isPlaying => false;
  @override
  Future<void> close() async {}
}

Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 5));
