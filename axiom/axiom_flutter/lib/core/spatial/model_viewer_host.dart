import 'dart:async';

import 'package:flutter/widgets.dart';

import 'model_viewer_host_stub.dart'
    if (dart.library.js_interop) 'model_viewer_host_web.dart'
    if (dart.library.io) 'model_viewer_host_io.dart';

/// Where the bundled Three.js viewer page lives, as an app asset.
const viewerPageAsset = 'assets/viewer/viewer.html';

/// The embedded viewer page. The page owns rendering and animation; Flutter
/// sends it actions and receives what the person tapped.
abstract class ModelViewerHost {
  /// False where this build has no way to embed a web page.
  bool get supported;

  /// Why [supported] is false.
  String get unsupportedReason;

  /// Messages from the page: ready, loaded, tap, error.
  Stream<Map<String, Object?>> get messages;

  void send(Map<String, Object?> message);

  Widget view();

  void dispose();
}

ModelViewerHost createModelViewerHost() => createHost();
