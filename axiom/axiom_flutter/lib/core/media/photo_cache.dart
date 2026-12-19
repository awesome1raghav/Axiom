import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/painting.dart';

import '../ports/ports.dart';

/// Inspection photographs are available for the current app run.
class PhotoCache {
  static const _limit = 40 * 1024 * 1024;
  final _photos = <String, Uint8List>{};
  var _bytes = 0;

  Uint8List? read(String id) => _photos[id];

  void keep(String id, Uint8List bytes) {
    if (_bytes + bytes.length > _limit) {
      throw const AxiomFailure(
        'Temporary photo storage is full. Delete a session with photos or restart AXIOM.',
      );
    }
    _photos[id] = bytes;
    _bytes += bytes.length;
  }

  void discard(String id) {
    final bytes = _photos.remove(id);
    if (bytes == null) return;
    _bytes -= bytes.length;
    unawaited(MemoryImage(bytes).evict());
  }

  void clear() {
    for (final id in _photos.keys.toList(growable: false)) {
      discard(id);
    }
  }
}
