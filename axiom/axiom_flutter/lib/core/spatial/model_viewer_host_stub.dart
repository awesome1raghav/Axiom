import 'dart:async';

import 'package:flutter/widgets.dart';

import 'model_viewer_host.dart';

ModelViewerHost createHost() => UnsupportedViewerHost(
  'This build cannot embed the 3D viewer.',
);

class UnsupportedViewerHost implements ModelViewerHost {
  UnsupportedViewerHost(this.unsupportedReason);

  @override
  final String unsupportedReason;

  @override
  bool get supported => false;

  @override
  Stream<Map<String, Object?>> get messages => const Stream.empty();

  @override
  void send(Map<String, Object?> message) {}

  @override
  Widget view() => const SizedBox.shrink();

  @override
  void dispose() {}
}
