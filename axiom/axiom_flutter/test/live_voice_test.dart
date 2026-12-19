import 'dart:convert';
import 'dart:typed_data';

import 'package:axiom/core/live/live_voice.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support_live_fakes.dart';

// The Live protocol exercised against a fake socket, microphone and
// speaker. This proves the message flow and lifecycle rules; it does not
// prove the real Gemini service accepts them.

void main() {
  late List<FakeTransport> sockets;
  late FakeMic mic;
  late FakePlayer player;
  late DateTime clock;

  LiveVoiceSession session({String key = 'test-key'}) => LiveVoiceSession(
    apiKey: key,
    model: 'gemini-live-1',
    channelFactory: (uri) {
      final socket = FakeTransport(uri);
      sockets.add(socket);
      return socket;
    },
    mic: mic,
    player: player,
    frameInterval: const Duration(milliseconds: 20),
    frameMaxAge: const Duration(milliseconds: 500),
    clock: () => clock,
  );

  Future<LiveVoiceSession> live() async {
    final s = session();
    await s.start();
    sockets.last.receive({'setupComplete': <String, Object>{}});
    await settle();
    return s;
  }

  setUp(() {
    sockets = [];
    mic = FakeMic();
    player = FakePlayer();
    clock = DateTime(2026, 12, 19, 10);
  });

  test('without a key nothing connects, and the reason is given', () async {
    final s = session(key: '');
    expect(s.status.value.phase, VoicePhase.unconfigured);
    expect(s.status.value.message, contains('Settings'));
    await s.start();
    expect(sockets, isEmpty);
  });

  test(
    'setup goes first, with the model, audio replies and the rules',
    () async {
      final s = session();
      await s.start();
      final socket = sockets.single;
      expect(socket.uri.queryParameters['key'], 'test-key');
      expect(socket.uri.path, contains('BidiGenerateContent'));
      final setup = socket.sent.first['setup'] as Map;
      expect(setup['model'], 'models/gemini-live-1');
      expect(setup['generationConfig']['responseModalities'], ['AUDIO']);
      final rules = setup['systemInstruction']['parts'][0]['text'] as String;
      expect(rules, contains('Never infer an expiry date'));
      expect(rules, contains('good to go'));
      expect(s.status.value.phase, VoicePhase.connecting);
      // No audio before the server has confirmed the setup.
      mic.chunks.add(Uint8List(4));
      await settle();
      expect(socket.ofKind('realtimeInput'), isEmpty);
    },
  );

  test('once live, microphone audio streams as 16 kHz PCM', () async {
    final s = await live();
    expect(s.status.value.phase, VoicePhase.live);
    mic.chunks.add(Uint8List.fromList([1, 2, 3, 4]));
    await settle();
    final audio = sockets.single.ofKind('realtimeInput').single;
    expect(audio['realtimeInput']['audio']['mimeType'], 'audio/pcm;rate=16000');
    expect(audio['realtimeInput']['audio']['data'], base64Encode([1, 2, 3, 4]));
  });

  test('muted means no microphone audio leaves the device', () async {
    final s = await live();
    s.setMuted(true);
    mic.chunks.add(Uint8List(4));
    await settle();
    expect(sockets.single.ofKind('realtimeInput'), isEmpty);
  });

  test('only the newest frame is sent, and a stale one is dropped', () async {
    final s = await live();
    s.offerFrame('old');
    s.offerFrame('new');
    await Future<void>.delayed(const Duration(milliseconds: 60));
    final frames = sockets.single
        .ofKind('realtimeInput')
        .map((m) => m['realtimeInput']['video']?['data'])
        .whereType<String>()
        .toList();
    expect(frames, ['new']);

    s.offerFrame('late');
    clock = clock.add(const Duration(seconds: 2));
    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(
      sockets.single
          .ofKind('realtimeInput')
          .where(
            (m) => m['realtimeInput']['video']?['data'] == 'late',
          ),
      isEmpty,
    );
  });

  test('spoken audio is played, and an interruption silences it', () async {
    await live();
    final pcm = base64Encode([0, 1, 0, 1]);
    sockets.single.receive({
      'serverContent': {
        'modelTurn': {
          'parts': [
            {
              'inlineData': {'mimeType': 'audio/pcm;rate=24000', 'data': pcm},
            },
          ],
        },
        'outputTranscription': {'text': 'Expiry passed.'},
      },
    });
    await settle();
    expect(player.played, hasLength(1));
    final clearsBefore = player.clears;
    sockets.single.receive({
      'serverContent': {'interrupted': true},
    });
    await settle();
    expect(player.clears, clearsBefore + 1);
  });

  test('readings go as context without prompting a reply, once each', () async {
    final s = await live();
    s.updateReadings('Expiry passed 18 days ago · GTIN 09501101530003');
    s.updateReadings('Expiry passed 18 days ago · GTIN 09501101530003');
    final context = sockets.single.ofKind('clientContent');
    expect(context, hasLength(1));
    expect(context.single['clientContent']['turnComplete'], isFalse);
  });

  test('a refusal during setup is reported, not retried', () async {
    final s = session();
    await s.start();
    await sockets.single.drop(1008, 'API key not valid');
    await settle();
    expect(s.status.value.phase, VoicePhase.error);
    expect(s.status.value.message, contains('API key not valid'));
    await Future<void>.delayed(const Duration(milliseconds: 700));
    expect(sockets, hasLength(1));
  });

  test(
    'a dropped live session reconnects and resumes, one socket at a time',
    () async {
      final s = await live();
      sockets.single.receive({
        'sessionResumptionUpdate': {'newHandle': 'h-1', 'resumable': true},
      });
      await settle();
      await sockets.single.drop(1011, 'internal');
      await settle();
      expect(s.status.value.phase, VoicePhase.reconnecting);
      expect(sockets.first.closed, isTrue);
      await Future<void>.delayed(const Duration(milliseconds: 600));
      expect(sockets, hasLength(2));
      final setup = sockets.last.sent.first['setup'] as Map;
      expect(setup['sessionResumption']['handle'], 'h-1');
      // The microphone is reopened only after the new setup completes.
      final startsBefore = mic.starts;
      sockets.last.receive({'setupComplete': <String, Object>{}});
      await settle();
      expect(mic.starts, startsBefore + 1);
    },
  );

  test('stop closes everything and nothing more is sent', () async {
    final s = await live();
    await s.stop();
    expect(s.status.value.phase, VoicePhase.idle);
    expect(sockets.single.closed, isTrue);
    expect(mic.stops, greaterThan(0));
    final before = sockets.single.sent.length;
    mic.chunks.add(Uint8List(4));
    s.offerFrame('after');
    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(sockets.single.sent.length, before);
  });

  test('a refused microphone keeps the session off and says why', () async {
    mic.allow = false;
    final s = session();
    await s.start();
    expect(sockets, isEmpty);
    expect(s.status.value.phase, VoicePhase.error);
    expect(s.status.value.message, contains('Labels keep working'));
  });
}
