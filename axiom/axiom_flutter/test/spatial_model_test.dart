import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:axiom/core/domain/domain.dart';
import 'package:axiom/core/preview/fixtures.dart';
import 'package:axiom/core/spatial/model_viewer_host.dart';
import 'package:axiom/core/spatial/spatial_model_controller.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeHost implements ModelViewerHost {
  FakeHost({this.supported = true});
  @override
  final bool supported;
  final sent = <Map<String, Object?>>[];
  final _in = StreamController<Map<String, Object?>>.broadcast();
  void emit(Map<String, Object?> m) => _in.add(m);
  @override
  Stream<Map<String, Object?>> get messages => _in.stream;
  @override
  void send(Map<String, Object?> message) => sent.add(message);
  @override
  String get unsupportedReason => 'no web view';
  @override
  Widget view() => const SizedBox();
  @override
  void dispose() {}
}

/// The node names and extras inside the committed GLB.
Map<String, Object?> glbJson() {
  final bytes = File('assets/models/ta1-rev-a.glb').readAsBytesSync();
  final data = ByteData.sublistView(bytes);
  expect(String.fromCharCodes(bytes.sublist(0, 4)), 'glTF');
  final length = data.getUint32(12, Endian.little);
  return jsonDecode(utf8.decode(bytes.sublist(20, 20 + length)))
      as Map<String, Object?>;
}

final ta1 = AxiomFixtures.components
    .where((c) => c.referenceId == 'ref-ta1')
    .toList();

Future<void> pump() => Future<void>.delayed(Duration.zero);

void main() {
  test(
    'generated unnamed meshes render without catalogue part controls',
    () async {
      final host = FakeHost();
      final model = SpatialModelController(
        host: host,
        modelAsset: 'generated',
        components: const [],
        loadAsset: (_) async => ByteData(24),
        generated: true,
        onTap: (_) => fail('Generated meshes must not select catalogue parts'),
      );
      addTearDown(model.dispose);
      host.emit({'type': 'ready'});
      await pump();
      host.emit({'type': 'loaded', 'meshCount': 1, 'parts': []});
      await pump();
      expect(model.phase, ModelPhase.ready);
      model.setExploded(true);
      expect(model.exploded, isFalse);
      host.emit({'type': 'tap', 'id': 'invented-part'});
      await pump();
      host.emit({'type': 'loaded', 'meshCount': 0, 'parts': []});
      await pump();
      expect(model.phase, ModelPhase.failed);
    },
  );
  test('every TA-1 model node is a catalogue part with an explode offset', () {
    final nodes = (glbJson()['nodes'] as List).cast<Map<String, Object?>>();
    final named = {
      for (final n in nodes)
        if (n['mesh'] != null) n['name'] as String: n,
    };
    for (final c in ta1) {
      expect(c.modelNodeName, c.id);
      expect(named.keys, contains(c.modelNodeName), reason: c.name);
      final explode = (named[c.id]!['extras'] as Map)['explode'] as List;
      expect(explode, hasLength(3));
      expect(explode.any((v) => v != 0), isTrue);
    }
    expect(
      AxiomFixtures.trainingAssemblyOne.modelAsset,
      'assets/models/ta1-rev-a.glb',
    );
  });

  test(
    'ready → model sent; loaded → parts checked against the catalogue',
    () async {
      final host = FakeHost();
      final m = SpatialModelController(
        host: host,
        modelAsset: 'm.glb',
        components: ta1,
        loadAsset: (_) async =>
            ByteData.sublistView(Uint8List.fromList([1, 2])),
      );
      host.emit({'type': 'ready'});
      await pump();
      expect(host.sent.single['type'], 'load');
      expect(m.phase, ModelPhase.loadingModel);
      host.emit({
        'type': 'loaded',
        'parts': ['cmp-ta1-shaft', 'cmp-ta1-coupling', 'cmp-ta1-housing'],
        'modelVersion': 'v1',
      });
      await pump();
      expect(m.phase, ModelPhase.ready);
      expect(
        m.missing.map((c) => c.id),
        containsAll(['cmp-ta1-bearing', 'cmp-ta1-sensor-mount']),
      );
    },
  );

  test(
    'selecting a connector highlights only documented connections',
    () async {
      final host = FakeHost();
      final m = SpatialModelController(
        host: host,
        modelAsset: 'm.glb',
        components: ta1,
        loadAsset: (_) async => ByteData(1),
      );
      host.emit({
        'type': 'loaded',
        'parts': [for (final c in ta1) c.id],
      });
      await pump();
      m.select('cmp-ta1-coupling');
      final select = host.sent.lastWhere((s) => s['type'] == 'select');
      expect(select['id'], 'cmp-ta1-coupling');
      expect(select['linked'], ['cmp-ta1-shaft']);
      expect(m.connectionsOf('cmp-ta1-shaft').map((c) => c.id), [
        'cmp-ta1-coupling',
      ]);
      m.select('cmp-ta1-sensor-mount');
      expect(
        host.sent.lastWhere((s) => s['type'] == 'select')['linked'],
        isEmpty,
      );
    },
  );

  test('taps on unknown nodes or empty space open nothing', () async {
    final host = FakeHost();
    final taps = <ComponentRef?>[];
    SpatialModelController(
      host: host,
      modelAsset: 'm.glb',
      components: ta1,
      loadAsset: (_) async => ByteData(1),
      onTap: taps.add,
    );
    host.emit({
      'type': 'loaded',
      'parts': ['cmp-ta1-shaft', 'stray-node'],
    });
    await pump();
    host
      ..emit({'type': 'tap', 'id': 'cmp-ta1-shaft'})
      ..emit({'type': 'tap', 'id': 'stray-node'})
      ..emit({'type': 'tap', 'id': 'cmp-ta1-coupling'})
      ..emit({'type': 'tap', 'id': null});
    await pump();
    expect(taps.map((c) => c?.id), ['cmp-ta1-shaft', null, null, null]);
  });

  test('viewer errors, a missing file and no web view are reported', () async {
    final host = FakeHost();
    final m = SpatialModelController(
      host: host,
      modelAsset: 'm.glb',
      components: ta1,
      loadAsset: (_) async => throw Exception('missing'),
    );
    host.emit({'type': 'ready'});
    await pump();
    expect(m.phase, ModelPhase.failed);
    expect(m.message, contains('not in this build'));
    host.emit({
      'type': 'error',
      'message': 'The 3D library could not be downloaded.',
    });
    await pump();
    expect(m.message, contains('could not be downloaded'));

    final none = SpatialModelController(
      host: FakeHost(supported: false),
      modelAsset: 'm.glb',
      components: ta1,
      loadAsset: (_) async => ByteData(1),
    );
    expect(none.phase, ModelPhase.unsupported);
  });
}
