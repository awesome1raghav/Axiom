import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../domain/domain.dart';
import 'model_viewer_host.dart';

enum ModelPhase { starting, loadingModel, ready, failed, unsupported }

/// Drives one embedded viewer for one reference model.
///
/// The model is trusted only as far as it agrees with the catalogue: a part
/// is selectable in 3D only when the loaded file contains a node with the
/// catalogue's `modelNodeName`. Connections always come from the
/// catalogue's documented relations, never from the geometry.
class SpatialModelController extends ChangeNotifier {
  SpatialModelController({
    required this.host,
    required this.modelAsset,
    required this.components,
    required this.loadAsset,
    this.onTap,
    this.generated = false,
  }) {
    if (!host.supported) {
      phase = ModelPhase.unsupported;
      message = host.unsupportedReason;
      return;
    }
    _sub = host.messages.listen(_onMessage);
  }

  final ModelViewerHost host;
  final bool generated;
  final String modelAsset;
  final List<ComponentRef> components;
  final Future<ByteData> Function(String asset) loadAsset;

  /// A tap on a part the catalogue documents. Null when empty space was
  /// tapped.
  final void Function(ComponentRef? component)? onTap;

  ModelPhase phase = ModelPhase.starting;
  String? message;
  String? modelVersion;
  bool exploded = false;
  String? selectedId;

  /// Catalogue parts the loaded model does not contain.
  List<ComponentRef> missing = const [];

  Set<String> _nodes = const {};
  StreamSubscription<Map<String, Object?>>? _sub;
  bool _disposed = false;

  bool inModel(ComponentRef c) =>
      c.modelNodeName != null && _nodes.contains(c.modelNodeName);

  /// Parts documented as connected to [id], in either direction.
  List<ComponentRef> connectionsOf(String id) {
    final self = components.where((c) => c.id == id).firstOrNull;
    final ids = <String>{
      ...?self?.relations
          .where((r) => r.kind == ComponentRelationKind.connectsTo)
          .map((r) => r.componentId),
      for (final c in components)
        if (c.relations.any(
          (r) =>
              r.kind == ComponentRelationKind.connectsTo && r.componentId == id,
        ))
          c.id,
    }..remove(id);
    return components.where((c) => ids.contains(c.id)).toList();
  }

  Future<void> _onMessage(Map<String, Object?> msg) async {
    switch (msg['type']) {
      case 'ready':
        await _sendModel();
      case 'loaded':
        _nodes = {...(msg['parts'] as List? ?? const []).whereType<String>()};
        modelVersion = msg['modelVersion'] as String?;
        missing = components.where((c) => !inModel(c)).toList();
        final valid = generated
            ? (msg['meshCount'] as int? ?? 0) > 0
            : _nodes.isNotEmpty;
        phase = valid ? ModelPhase.ready : ModelPhase.failed;
        message = !valid ? 'The model file contains no named parts.' : null;
        _sync();
        _notify();
      case 'tap':
        if (generated) return;
        final node = msg['id'] as String?;
        final hit = node == null
            ? null
            : components
                  .where((c) => c.modelNodeName == node && inModel(c))
                  .firstOrNull;
        onTap?.call(hit);
      case 'error':
        phase = ModelPhase.failed;
        message = msg['message'] as String? ?? 'The 3D viewer failed.';
        _notify();
    }
  }

  Future<void> _sendModel() async {
    phase = ModelPhase.loadingModel;
    _notify();
    try {
      final bytes = await loadAsset(modelAsset);
      host.send({
        'type': 'load',
        'generated': generated,
        'glb': base64Encode(
          bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
        ),
      });
    } catch (_) {
      phase = ModelPhase.failed;
      message = 'The model file is not in this build.';
      _notify();
    }
  }

  /// Selects a catalogue part everywhere; highlights its documented
  /// connections. Null clears.
  void select(String? id) {
    selectedId = id;
    _sync();
    _notify();
  }

  void setExploded(bool on) {
    if (generated) return;
    exploded = on;
    host.send({'type': 'explode', 'on': on});
    _notify();
  }

  void resetView() => host.send({'type': 'reset'});

  void _sync() {
    if (phase != ModelPhase.ready || generated) return;
    final part = components.where((c) => c.id == selectedId).firstOrNull;
    host.send({
      'type': 'select',
      'id': part != null && inModel(part) ? part.modelNodeName : null,
      'linked': [
        if (part != null)
          for (final c in connectionsOf(part.id))
            if (inModel(c)) c.modelNodeName,
      ],
    });
    host.send({'type': 'explode', 'on': exploded});
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_sub?.cancel());
    host.dispose();
    super.dispose();
  }
}
