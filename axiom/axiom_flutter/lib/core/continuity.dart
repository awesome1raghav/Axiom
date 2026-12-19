import 'dart:math' as math;

import 'package:flutter/widgets.dart';

double _clamp(double v, double a, double b) => math.max(a, math.min(b, v));

/// Section framing has no miniature bridge: adjacent chapters share a full-size
/// art lane and the component transforms carry the storytelling. A direct port
/// of the original `continuity.js`, kept identical so the handover behaviour
/// and its node check still describe the shipped build.
Rect frameAt(double t, List<Rect> frames) {
  final x = _clamp(t, 0, frames.length - 1);
  final i = math.min(frames.length - 2, x.floor());
  final f = x - i;
  final u = f * f * (3 - 2 * f);
  final a = frames[i];
  final b = frames[i + 1];
  return Rect.fromLTRB(
    a.left + (b.left - a.left) * u,
    a.top + (b.top - a.top) * u,
    a.right + (b.right - a.right) * u,
    a.bottom + (b.bottom - a.bottom) * u,
  );
}

/// Keeps a section's art lane inside the viewport and above the header, and
/// never lets it collapse below a readable size.
Rect visibleFrame(Rect rect, double width, double height, double top) {
  final margin = math.min(24.0, width * .035);
  final available = math.max(100.0, height - top - 16);
  final w = _clamp(
    rect.width,
    math.min(300.0, width - margin * 2),
    width - margin * 2,
  );
  final h = _clamp(rect.height, math.min(height * .66, available), available);
  final x = _clamp(
    (rect.left + rect.right - w) / 2,
    margin,
    width - margin - w,
  );
  final y = _clamp((rect.top + rect.bottom - h) / 2, top, height - 16 - h);
  return Rect.fromLTWH(x, y, w, h);
}
