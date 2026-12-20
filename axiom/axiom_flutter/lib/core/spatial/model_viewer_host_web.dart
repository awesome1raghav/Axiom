import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:ui_web' as ui_web;

import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

import 'model_viewer_host.dart';

ModelViewerHost createHost() => _IframeHost();

var _next = 0;

/// The viewer page in an iframe, spoken to with postMessage. Only messages
/// from this iframe's own window are accepted.
class _IframeHost implements ModelViewerHost {
  _IframeHost() {
    _viewType = 'axiom-model-viewer-${_next++}';
    _frame = web.document.createElement('iframe') as web.HTMLIFrameElement
      ..src = ui_web.assetManager.getAssetUrl(viewerPageAsset)
      ..style.border = '0'
      ..style.width = '100%'
      ..style.height = '100%';
    ui_web.platformViewRegistry.registerViewFactory(
      _viewType,
      (int _) => _frame,
    );
    _listener = ((web.MessageEvent event) {
      if (event.source != _frame.contentWindow) return;
      final data = event.data;
      if (!data.isA<JSString>()) return;
      try {
        final decoded = jsonDecode((data as JSString).toDart);
        if (decoded is Map<String, Object?> &&
            decoded['source'] == 'axiom-viewer') {
          _messages.add(decoded);
        }
      } catch (_) {}
    }).toJS;
    web.window.addEventListener('message', _listener);
  }

  late final String _viewType;
  late final web.HTMLIFrameElement _frame;
  late final JSFunction _listener;
  final _messages = StreamController<Map<String, Object?>>.broadcast();

  @override
  bool get supported => true;

  @override
  String get unsupportedReason => '';

  @override
  Stream<Map<String, Object?>> get messages => _messages.stream;

  @override
  void send(Map<String, Object?> message) {
    _frame.contentWindow?.postMessage(
      jsonEncode({...message, 'target': 'axiom-viewer'}).toJS,
      '*'.toJS,
    );
  }

  @override
  Widget view() => HtmlElementView(viewType: _viewType);

  @override
  void dispose() {
    web.window.removeEventListener('message', _listener);
    unawaited(_messages.close());
  }
}
