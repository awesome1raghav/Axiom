import 'dart:convert';
import 'dart:typed_data';

import 'package:axiom/core/live/coach_loop.dart';
import 'package:axiom/core/live/coaching.dart';
import 'package:axiom/core/live/live_voice.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support_live_fakes.dart';

// The whole coaching path over a FAKE socket: real session, real loop, real
// controller, with the model's tool calls simulated. This proves what AXIOM
// sends and how it reacts; it is not a demonstration with a real model.

Map<String, Object?> obs(int checkId, String kind) => {
  'check_id': checkId,
  ...switch (kind) {
    'youtube' => {
      'view_quality': 'clear',
      'foreground_app': 'YouTube',
      'evidence': 'app_open',
      'goal_met': false,
      'conflicts_goal': true,
    },
    'whatsapp' => {
      'view_quality': 'clear',
      'foreground_app': 'WhatsApp',
      'evidence': 'app_open',
      'goal_met': true,
      'conflicts_goal': false,
    },
    'icon' => {
      'view_quality': 'clear',
      'evidence': 'icon_only',
      'goal_met': true,
      'conflicts_goal': false,
    },
    _ => {
      'view_quality': 'unclear',
      'evidence': 'other',
      'goal_met': false,
      'conflicts_goal': false,
    },
  },
};

void main() {
  late FakeTransport socket;
  late FakeMic mic;
  late FakePlayer player;
  late CoachingController coach;
  late LiveVoiceSession voice;
  late CoachLoop loop;
  var callId = 0;
  var frames = 0;

  setUp(() async {
    mic = FakeMic();
    player = FakePlayer();
    coach = CoachingController();
    frames = 0;
    late CoachLoop bound;
    voice = LiveVoiceSession(
      credentials: () async => const LiveCredential.token('auth_tokens/t1'),
      tools: coachingTools,
      onToolCall: (name, args) => bound.handleTool(name, args),
      channelFactory: (uri) => socket = FakeTransport(uri),
      mic: mic,
      player: player,
      instruction: liveGuidanceInstruction + coachingInstruction,
    );
    // A camera frame with no barcode in it: just pixels.
    loop = bound = CoachLoop(
      coach: coach,
      voice: voice,
      grabFrame: () async =>
          (data: 'frame-${++frames}', mimeType: 'image/jpeg'),
      settle: const Duration(milliseconds: 5),
    );
    await voice.start();
    socket.receive({'setupComplete': <String, Object>{}});
    await settle();
  });

  tearDown(() => voice.dispose());

  /// The model calls a function; returns the app's response to it.
  Future<Map<String, dynamic>> modelCalls(
    String name,
    Map<String, Object?> args,
  ) async {
    final before = socket.ofKind('toolResponse').length;
    socket.receive({
      'toolCall': {
        'functionCalls': [
          {'id': 'c${++callId}', 'name': name, 'args': args},
        ],
      },
    });
    await settle();
    final responses = socket.ofKind('toolResponse');
    expect(responses.length, before + 1);
    final r = responses.last['toolResponse']['functionResponses'][0];
    expect(r['id'], 'c$callId');
    return Map<String, dynamic>.from(r['response'] as Map);
  }

  /// Runs one check; returns the check id the app asked about.
  Future<int> check() async {
    await loop.tick();
    final turn = socket.ofKind('clientContent').last['clientContent'];
    expect(turn['turnComplete'], isTrue);
    final text = turn['turns'][0]['parts'][0]['text'] as String;
    return int.parse(RegExp(r'check_id=(\d+)').firstMatch(text)!.group(1)!);
  }

  test('server token is used on the constrained endpoint, with tools', () {
    expect(socket.uri.path, endsWith('BidiGenerateContentConstrained'));
    expect(socket.uri.queryParameters['access_token'], 'auth_tokens/t1');
    expect(socket.uri.queryParameters.containsKey('key'), isFalse);
    final setup = socket.sent.first['setup'] as Map;
    final names = (setup['tools'][0]['functionDeclarations'] as List).map(
      (d) => d['name'],
    );
    expect(names, containsAll(['set_goal', 'report_observation']));
    expect(voice.credentialSource, 'server token');
  });

  test('spoken goal → set_goal → first instruction is spoken', () async {
    final r = await modelCalls('set_goal', {
      'goal': 'open WhatsApp',
      'first_instruction': 'Unlock the phone and go to the home screen.',
    });
    expect(coach.goal, 'open WhatsApp');
    expect(r['say'], 'Unlock the phone and go to the home screen.');
  });

  test('no barcode needed: a check sends a fresh frame, then asks', () async {
    coach.setGoal('open WhatsApp');
    await check();
    final video = socket
        .ofKind('realtimeInput')
        .where((m) => m['realtimeInput']['video'] != null)
        .toList();
    expect(video.last['realtimeInput']['video']['data'], 'frame-1');
    final idxFrame = socket.sent.indexOf(video.last);
    final idxCheck = socket.sent.indexOf(socket.ofKind('clientContent').last);
    expect(idxFrame, lessThan(idxCheck), reason: 'frame first, then check');
    expect(voice.holdFrames, isTrue, reason: 'checked frame stays latest');
  });

  test('YouTube twice → spoken correction; WhatsApp twice → done', () async {
    coach.setGoal('open WhatsApp');
    expect(
      (await modelCalls(
        'report_observation',
        obs(await check(), 'youtube'),
      ))['say'],
      '',
    );
    final correction = await modelCalls(
      'report_observation',
      obs(await check(), 'youtube'),
    );
    expect(
      correction['say'],
      'You opened YouTube. Go back — we’re trying to open WhatsApp.',
    );
    expect(correction['instruction'], startsWith('Say exactly this'));
    expect(coach.status, CoachStatus.wrongAction);

    await modelCalls('report_observation', obs(await check(), 'whatsapp'));
    final done = await modelCalls(
      'report_observation',
      obs(await check(), 'whatsapp'),
    );
    expect(done['say'], 'That’s done. WhatsApp is open.');
    expect(coach.status, CoachStatus.completed);
    final checks = socket.ofKind('clientContent').length;
    await loop.tick();
    expect(
      socket.ofKind('clientContent').length,
      checks,
      reason: 'no more checks',
    );
  });

  test('icon only, repeatedly → never completed', () async {
    coach.setGoal('open WhatsApp');
    for (var i = 0; i < 4; i++) {
      await modelCalls('report_observation', obs(await check(), 'icon'));
    }
    expect(coach.status, isNot(CoachStatus.completed));
  });

  test('blurred twice → asks for a clearer view', () async {
    coach.setGoal('open WhatsApp');
    await modelCalls('report_observation', obs(await check(), 'blur'));
    final r = await modelCalls(
      'report_observation',
      obs(await check(), 'blur'),
    );
    expect(r['say'], contains('can’t read the screen'));
  });

  test('goal changed while a check is out → its answer is discarded', () async {
    coach.setGoal('open WhatsApp');
    final old = await check();
    await modelCalls('set_goal', {'goal': 'open YouTube'});
    final r = await modelCalls('report_observation', obs(old, 'youtube'));
    expect(r['accepted'], isFalse);
    expect(r['say'], '');
    expect(coach.status, CoachStatus.observing);
  });

  test('no check is sent while the model is still speaking', () async {
    coach.setGoal('open WhatsApp');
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
    await loop.tick();
    expect(socket.ofKind('clientContent'), isEmpty);
  });

  test('voice disconnects → coaching pauses, nothing is sent', () async {
    coach.setGoal('open WhatsApp');
    await socket.drop(1011, 'gone');
    await settle();
    final before = socket.sent.length;
    await loop.tick();
    expect(socket.sent.length, before);
  });

  test('stop → no media goes out and playback is cleared', () async {
    coach.setGoal('open WhatsApp');
    final clears = player.clears;
    await voice.stop();
    final before = socket.sent.length;
    await loop.tick();
    voice.offerFrame('late');
    expect(voice.sendFrameNow('late'), isFalse);
    expect(socket.sent.length, before);
    expect(socket.closed, isTrue);
    expect(player.clears, greaterThan(clears));
    expect(mic.stops, greaterThan(0));
  });

  test(
    'pause → no microphone audio, frames or checks leave the device',
    () async {
      coach.setGoal('open WhatsApp');
      loop.pause();
      final before = socket.sent.length;
      mic.chunks.add(Uint8List(4));
      voice.offerFrame('paused-frame');
      await loop.tick();
      await Future<void>.delayed(const Duration(milliseconds: 1200));
      expect(socket.sent.length, before);
      loop.resume();
      await loop.tick();
      expect(socket.sent.length, greaterThan(before));
    },
  );
}
