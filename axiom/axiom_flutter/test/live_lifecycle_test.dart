import 'dart:async';
import 'dart:convert';

import 'package:axiom/core/live/coach_loop.dart';
import 'package:axiom/core/live/coaching.dart';
import 'package:axiom/core/live/live_voice.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support_live_fakes.dart';

class PendingPermissionMic extends FakeMic {
  final permission = Completer<bool>();

  @override
  Future<bool> requestPermission() => permission.future;
}

void main() {
  test('pause clears playback and prevents late audio or new turns', () async {
    late FakeTransport socket;
    final player = FakePlayer();
    final voice = LiveVoiceSession(
      apiKey: 'fixture',
      mic: FakeMic(),
      player: player,
      channelFactory: (uri) => socket = FakeTransport(uri),
    );
    await voice.start();
    socket.receive({'setupComplete': <String, Object>{}});
    await settle();
    final clears = player.clears;
    voice.paused = true;
    socket.receive({
      'serverContent': {
        'modelTurn': {
          'parts': [
            {
              'inlineData': {
                'mimeType': 'audio/pcm;rate=24000',
                'data': base64Encode([0, 0]),
              },
            },
          ],
        },
      },
    });
    await settle();
    expect(player.clears, greaterThan(clears));
    expect(player.played, isEmpty);
    expect(voice.sendTurn('Should not be sent'), isFalse);
    await voice.dispose();
  });
  test(
    'Stop while microphone permission is pending cannot reopen Live',
    () async {
      final mic = PendingPermissionMic();
      final sockets = <FakeTransport>[];
      final voice = LiveVoiceSession(
        apiKey: 'fixture',
        mic: mic,
        player: FakePlayer(),
        channelFactory: (uri) {
          final socket = FakeTransport(uri);
          sockets.add(socket);
          return socket;
        },
      );
      final starting = voice.start();
      await settle();
      await voice.stop();
      mic.permission.complete(true);
      await starting;
      expect(sockets, isEmpty);
      expect(voice.status.value.phase, VoicePhase.idle);
      await voice.dispose();
    },
  );

  test(
    'Repeated Start shares one pending permission request/session',
    () async {
      final mic = PendingPermissionMic();
      final sockets = <FakeTransport>[];
      final voice = LiveVoiceSession(
        apiKey: 'fixture',
        mic: mic,
        player: FakePlayer(),
        channelFactory: (uri) {
          final socket = FakeTransport(uri);
          sockets.add(socket);
          return socket;
        },
      );
      final first = voice.start();
      final second = voice.start();
      mic.permission.complete(true);
      await Future.wait([first, second]);
      expect(sockets, hasLength(1));
      await voice.dispose();
    },
  );

  test(
    'Stopping during a frame grab discards the result and pending check',
    () async {
      final pending = Completer<CoachFrame?>();
      late FakeTransport socket;
      final voice = LiveVoiceSession(
        apiKey: 'fixture',
        mic: FakeMic(),
        player: FakePlayer(),
        channelFactory: (uri) => socket = FakeTransport(uri),
      );
      final coach = CoachingController()..setGoal('open WhatsApp');
      final loop = CoachLoop(
        coach: coach,
        voice: voice,
        grabFrame: () => pending.future,
        settle: Duration.zero,
      );
      await voice.start();
      socket.receive({'setupComplete': <String, Object>{}});
      await settle();
      final checking = loop.tick();
      loop.stop();
      pending.complete((data: 'late-frame', mimeType: 'image/jpeg'));
      await checking;
      expect(socket.ofKind('clientContent'), isEmpty);
      expect(socket.ofKind('realtimeInput'), isEmpty);
      expect(coach.hasOpenCheck, isFalse);
      await voice.dispose();
      coach.dispose();
    },
  );

  test('An old tool result cannot release a newer checked frame', () async {
    late FakeTransport socket;
    final voice = LiveVoiceSession(
      apiKey: 'fixture',
      mic: FakeMic(),
      player: FakePlayer(),
      channelFactory: (uri) => socket = FakeTransport(uri),
    );
    final coach = CoachingController()..setGoal('open WhatsApp');
    final loop = CoachLoop(
      coach: coach,
      voice: voice,
      grabFrame: () async => (data: 'frame', mimeType: 'image/jpeg'),
      settle: Duration.zero,
    );
    await voice.start();
    socket.receive({'setupComplete': <String, Object>{}});
    await settle();
    await loop.tick();
    coach.setGoal('open YouTube');
    await loop.tick();
    final result = await loop.handleTool('report_observation', {
      'check_id': 1,
      'view_quality': 'clear',
      'evidence': 'app_open',
      'foreground_app': 'WhatsApp',
      'goal_met': true,
    });
    expect(result['accepted'], isFalse);
    expect(voice.holdFrames, isTrue);
    expect(coach.hasOpenCheck, isTrue);
    loop.stop();
    await voice.dispose();
    coach.dispose();
  });
}
