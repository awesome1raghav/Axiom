import 'dart:typed_data';

import 'package:axiom/core/domain/domain.dart';
import 'package:axiom/core/live/live_voice.dart';
import 'package:axiom/core/ports/ports.dart';
import 'package:axiom/core/preview/fixtures.dart';
import 'package:axiom/core/voice/session_voice_tools.dart';
import 'package:axiom_client/axiom_client.dart' as api;
import 'package:flutter_test/flutter_test.dart';

import 'support_live_fakes.dart';

// Tool behaviour and push-to-talk messages against fakes. This does not
// prove that the Gemini Live service picks these tools for real speech.

class FakeLots implements LotsGateway {
  String? asked = 'never';
  bool fail = false;
  @override
  Future<api.LotExpiryAnswer> expiryOrder(String? gtin) async {
    asked = gtin;
    if (fail) {
      throw const AxiomFailure('The AXIOM server could not be reached.');
    }
    return api.LotExpiryAnswer(
      gtin: '02001234000017',
      isDemoProduct: true,
      basis: gtin == null ? 'last_scan' : 'requested',
      entries: [
        api.LotExpiryEntry(
          lotCode: 'DEMO-A1',
          date: '2027-03-31',
          precision: 'day',
          kind: 'expiry',
          source: 'demo_registry',
          detail: 'Registered lot (demo data).',
        ),
      ],
      issues: const [],
      statement: 'For the demo product, lot DEMO-A1 expires first: 2027-03-31.',
    );
  }
}

final parts = AxiomFixtures.components
    .where((c) => c.referenceId == 'ref-ta1')
    .toList();

void main() {
  late FakeLots lots;
  late List<ComponentRef> shown;
  late List<api.LotExpiryAnswer> answers;
  String? selected;

  SessionVoiceTools tools({LotsGateway? gateway}) => SessionVoiceTools(
    lots: gateway,
    parts: () => parts,
    sources: () => AxiomFixtures.sources,
    selectedId: () => selected,
    onShowPart: shown.add,
    onLotAnswer: answers.add,
  );

  setUp(() {
    lots = FakeLots();
    shown = [];
    answers = [];
    selected = null;
  });

  test(
    'lot question returns the server statement verbatim and shows it',
    () async {
      final result = await tools(
        gateway: lots,
      ).handle('which_lot_expires_first', {});
      expect(lots.asked, isNull, reason: 'no gtin: server uses last scan');
      expect(
        result['statement'],
        'For the demo product, lot DEMO-A1 expires first: 2027-03-31.',
      );
      expect((result['lots'] as List).single, containsPair('lot', 'DEMO-A1'));
      expect(answers, hasLength(1));
    },
  );

  test('lot question without sign-in or server says so', () async {
    expect(
      (await tools().handle('which_lot_expires_first', {}))['error'],
      contains('Sign in'),
    );
    lots.fail = true;
    expect(
      (await tools(
        gateway: lots,
      ).handle('which_lot_expires_first', {}))['error'],
      contains('could not be reached'),
    );
    expect(answers, isEmpty);
  });

  test(
    'show connections: selects the part and returns documented links',
    () async {
      final result = await tools(
        gateway: lots,
      ).handle('show_part_connections', {'part': 'coupling'});
      expect(shown.single.id, 'cmp-ta1-coupling');
      expect(result['connectsTo'], ['Drive shaft']);
      expect(result['sources'], isNotEmpty);
      expect(result['shownIn3D'], isTrue);
    },
  );

  test('"this" uses the selected part; unknown parts are refused', () async {
    selected = 'cmp-ta1-shaft';
    final t = tools(gateway: lots);
    expect(
      (await t.handle('show_part_connections', {}))['part'],
      'Drive shaft',
    );
    final miss = await t.handle('show_part_connections', {
      'part': 'flux valve',
    });
    expect(miss['error'], contains('No documented part'));
    expect(miss['documentedParts'], contains('Coupling'));
    expect(shown.map((p) => p.id), ['cmp-ta1-shaft']);
  });

  test('the instruction lists the parts and forbids computing dates', () {
    final text = sessionVoiceInstruction(parts);
    expect(text, contains('Coupling (cmp-ta1-coupling)'));
    expect(text, contains('word for word'));
    expect(sessionVoiceTools.map((t) => t['name']), [
      'which_lot_expires_first',
      'show_part_connections',
    ]);
  });

  test('push-to-talk: audio only while held; release ends the turn', () async {
    final sockets = <FakeTransport>[];
    final mic = FakeMic();
    final s = LiveVoiceSession(
      apiKey: 'test-key',
      tools: sessionVoiceTools,
      onToolCall: tools(gateway: lots).handle,
      channelFactory: (uri) => (sockets..add(FakeTransport(uri))).last,
      mic: mic,
      player: FakePlayer(),
    )..setMuted(true);
    await s.start();
    sockets.last.receive({'setupComplete': <String, Object>{}});
    await settle();
    final setup = sockets.last.ofKind('setup').single['setup'] as Map;
    expect(
      (setup['tools'] as List).single['functionDeclarations'],
      hasLength(2),
    );

    mic.chunks.add(Uint8List(4));
    await settle();
    expect(sockets.last.ofKind('realtimeInput'), isEmpty, reason: 'muted');

    s.setMuted(false);
    mic.chunks.add(Uint8List(4));
    await settle();
    s
      ..setMuted(true)
      ..endUserTurn();
    final inputs = sockets.last.ofKind('realtimeInput');
    expect(inputs.first['realtimeInput'], contains('audio'));
    expect(inputs.last['realtimeInput'], {'audioStreamEnd': true});

    sockets.last.receive({
      'toolCall': {
        'functionCalls': [
          {
            'id': 'c1',
            'name': 'show_part_connections',
            'args': {'part': 'Coupling'},
          },
        ],
      },
    });
    await settle();
    final response = sockets.last.ofKind('toolResponse').single;
    final body =
        ((response['toolResponse'] as Map)['functionResponses'] as List).single
            as Map;
    expect((body['response'] as Map)['connectsTo'], ['Drive shaft']);
    expect(shown.single.id, 'cmp-ta1-coupling');
    await s.stop();
  });
}
