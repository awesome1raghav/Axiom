import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'model_viewer_host.dart';
import 'model_viewer_host_stub.dart';

ModelViewerHost createHost() => Platform.isAndroid || Platform.isIOS
    ? _WebViewHost()
    : UnsupportedViewerHost(
        'The 3D viewer runs on Android, iOS and the web app.',
      );

/// The viewer page in a WebView, spoken to through a JavaScript channel.
class _WebViewHost implements ModelViewerHost {
  _WebViewHost() {
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFF0D0F12))
      ..addJavaScriptChannel(
        'AxiomViewer',
        onMessageReceived: (message) {
          try {
            final decoded = jsonDecode(message.message);
            if (decoded is Map<String, Object?>) _messages.add(decoded);
          } catch (_) {}
        },
      );
    unawaited(_controller.loadFlutterAsset(viewerPageAsset));
  }

  late final WebViewController _controller;
  final _messages = StreamController<Map<String, Object?>>.broadcast();

  @override
  bool get supported => true;

  @override
  String get unsupportedReason => '';

  @override
  Stream<Map<String, Object?>> get messages => _messages.stream;

  @override
  void send(Map<String, Object?> message) {
    final text = jsonEncode(jsonEncode({...message, 'target': 'axiom-viewer'}));
    unawaited(_controller.runJavaScript('window.axiomReceive($text)'));
  }

  @override
  Widget view() => WebViewWidget(controller: _controller);

  @override
  void dispose() => unawaited(_messages.close());
}
