import 'dart:async';
import 'dart:js_interop';
import 'dart:ui_web' as ui_web;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

import '../interop/sculpture_js.dart';

const String kSculptureViewType = 'axiom-stage';

web.HTMLElement? _host;
bool _factoryRegistered = false;

/// One platform view, one host element, one scene. The factory is registered
/// once and hands back the same host on a rebuild, so a Flutter view change
/// never costs the WebGL context.
void registerSculptureView() {
  if (_factoryRegistered) return;
  _factoryRegistered = true;
  ui_web.platformViewRegistry.registerViewFactory(kSculptureViewType, (int id) {
    final host = _host ??=
        (web.document.createElement('div') as web.HTMLElement)
          ..style.position = 'relative'
          ..style.width = '100%'
          ..style.height = '100%'
          ..style.overflow = 'hidden';
    sculptureApi?.attach(host);
    return host;
  });
}

/// Drives the renderer from Flutter's own scheduler.
///
/// The scene is render-on-demand: `renderFrame` returns false the moment
/// nothing is moving, and after a short grace period the ticker stops, so an
/// idle page costs no frames. Any state change wakes it again.
class SculptureController extends ChangeNotifier {
  SculptureController({required TickerProvider vsync}) {
    _ticker = vsync.createTicker(_onTick);
  }

  late final Ticker _ticker;
  Duration _last = Duration.zero;
  int _idleFrames = 0;

  bool _ready = false;
  bool _failed = false;
  bool _disposed = false;

  bool get ready => _ready;
  bool get failed => _failed;

  /// True once we know whether 3D is available, either way.
  bool get settled => _ready || _failed;

  Future<void> start({required bool compact, required bool reduced}) async {
    registerSculptureView();
    final api = await _waitForApi();
    if (_disposed) return;
    if (api == null) {
      _failed = true;
      notifyListeners();
      return;
    }
    if (_host != null) api.attach(_host!);
    final ok = (await api.init(compact, reduced).toDart).toDart;
    if (_disposed) return;
    _ready = ok;
    _failed = !ok;
    notifyListeners();
    if (ok) wake();
  }

  /// `adapter.js` is a module script, so it may evaluate a tick after the
  /// first Flutter frame. Waiting beats racing it.
  Future<AxiomSculptureJs?> _waitForApi() async {
    for (var attempt = 0; attempt < 80; attempt++) {
      final api = sculptureApi;
      if (api != null) return api;
      await Future<void>.delayed(const Duration(milliseconds: 25));
    }
    return null;
  }

  void wake() {
    if (_disposed || !_ready) return;
    _idleFrames = 0;
    if (!_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    }
  }

  void _onTick(Duration elapsed) {
    final api = sculptureApi;
    if (api == null) return;
    final raw = _last == Duration.zero
        ? 1 / 60
        : (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    final dt = raw.clamp(.001, .05);
    final busy = api.renderFrame(dt);
    if (busy) {
      _idleFrames = 0;
    } else if (++_idleFrames > 10) {
      _ticker.stop();
    }
  }

  // ---- state pushed into the renderer -----------------------------------

  void setProgress(double t) {
    sculptureApi?.setProgress(t);
    wake();
  }

  void setView(Rect rect) {
    sculptureApi?.setView(rect.left, rect.top, rect.right, rect.bottom);
    wake();
  }

  void setCapability(int index) {
    sculptureApi?.setCapability(index);
    wake();
  }

  void setPointer(double x, double y) {
    sculptureApi?.setPointer(x, y);
    wake();
  }

  void setDark(bool on) {
    sculptureApi?.setDark(on);
    wake();
  }

  void setReduced(bool on) {
    sculptureApi?.setReduced(on);
    wake();
  }

  void setVisible(bool on) {
    sculptureApi?.setVisible(on);
    if (on) {
      wake();
    } else if (_ticker.isActive) {
      _ticker.stop();
    }
  }

  void jump(double t) {
    sculptureApi?.jump(t);
    wake();
  }

  void intro() {
    sculptureApi?.intro();
    wake();
  }

  void pulse(int index) {
    sculptureApi?.pulse(index);
    wake();
  }

  void release(int index) {
    sculptureApi?.release(index);
    wake();
  }

  void resize({required bool compact}) {
    sculptureApi?.resize(compact);
    wake();
  }

  void setConnections(List<Offset> anchors, double opacity) {
    final api = sculptureApi;
    if (api == null) return;
    api.setConnections(
      anchors.map((a) => a.dx.toJS).toList().toJS,
      anchors.map((a) => a.dy.toJS).toList().toJS,
      opacity,
    );
    wake();
  }

  String inspect() => sculptureApi?.inspect() ?? '{"ready":false}';

  @override
  void dispose() {
    _disposed = true;
    if (_ticker.isActive) _ticker.stop();
    _ticker.dispose();
    sculptureApi?.dispose();
    super.dispose();
  }
}

class SculptureStage extends StatelessWidget {
  const SculptureStage({super.key});

  @override
  Widget build(BuildContext context) =>
      const HtmlElementView(viewType: kSculptureViewType);
}
