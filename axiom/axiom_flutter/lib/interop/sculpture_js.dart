import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// The Dart side of the Three.js adapter. The renderer itself is untouched
/// JavaScript; everything here is a thin, typed call across the boundary.
/// Flutter owns the state and pushes values in — nothing is read back except
/// whether the scene still has motion to resolve.
@JS('axiomSculpture')
external AxiomSculptureJs? get _sculptureApi;

extension type AxiomSculptureJs._(JSObject _) implements JSObject {
  external void attach(web.HTMLElement host);
  external JSPromise<JSBoolean> init(bool compact, bool reduced);
  external bool ready();
  external bool failed();

  external void setProgress(double t);
  external void setCapability(int index);
  external void setView(double left, double top, double right, double bottom);
  external void setPointer(double x, double y);
  external void setDark(bool on);
  external void setReduced(bool on);
  external void setVisible(bool on);
  external void jump(double t);
  external void intro();
  external void pulse(int index);
  external void release(int index);
  external void resize(bool compact);
  external void setConnections(
    JSArray<JSNumber> xs,
    JSArray<JSNumber> ys,
    double opacity,
  );
  external bool renderFrame(double dt);
  external String inspect();
  external void dispose();
}

/// Null before `adapter.js` has evaluated, which cannot happen after the first
/// frame; every call site treats absence as "no 3D" rather than an error.
AxiomSculptureJs? get sculptureApi => _sculptureApi;
