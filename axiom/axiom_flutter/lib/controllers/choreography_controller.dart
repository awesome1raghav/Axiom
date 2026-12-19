import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../core/continuity.dart';
import 'sculpture_controller.dart';

/// Scroll owns section composition; capability selection owns only the
/// capabilities pose; pointer is a small final offset. One controller, as in
/// the original — the sculpture is never told two different stories.
class ChoreographyController extends ChangeNotifier {
  ChoreographyController({
    required TickerProvider vsync,
    required this.sculpture,
  }) {
    _ticker = vsync.createTicker(_onTick);
  }

  final SculptureController sculpture;
  late final Ticker _ticker;
  Duration _last = Duration.zero;
  bool _disposed = false;

  /// Section mid-points in scroll coordinates, and the art lane for each.
  List<double> _centers = const [0, 1, 2, 3];
  List<Rect> _frames = const [Rect.zero, Rect.zero, Rect.zero, Rect.zero];
  double _viewportHeight = 1;
  double _scroll = 0;

  double _target = 0;
  double _display = 0;
  double _darkAmount = 0;
  bool _dark = false;
  int _active = 0;
  int _capability = 0;
  bool _reduced = false;

  List<Offset> _anchors = const [];
  double _connectorAlpha = 0;

  double get progress => _display;
  double get darkAmount => _darkAmount;
  bool get isDark => _dark;
  int get activeIndex => _active;
  int get capability => _capability;
  bool get reduced => _reduced;
  double get connectorAlpha => _connectorAlpha;

  /// The scroll position that centres a section, matching the original's
  /// `scrollProgress` midpoint so navigation and choreography agree.
  double offsetForSection(int index) =>
      math.max(0, _centers[index] - _viewportHeight / 2);

  void setReduced(bool value) {
    if (_reduced == value) return;
    _reduced = value;
    sculpture.setReduced(value);
    if (value) {
      _display = _target;
      _darkAmount = _dark ? 1 : 0;
      sculpture.jump(_display);
    }
    _wake();
    notifyListeners();
  }

  void setGeometry({
    required List<double> centers,
    required List<Rect> frames,
    required double viewportHeight,
  }) {
    _centers = centers;
    _frames = frames;
    _viewportHeight = viewportHeight;
    _recompute(immediate: _display == 0 && _scroll == 0);
  }

  void setScroll(double offset) {
    _scroll = offset;
    _recompute();
  }

  void setAnchors(List<Offset> anchors) {
    _anchors = anchors;
    _pushConnections();
  }

  void selectCapability(int index, {bool pulse = true}) {
    if (index == _capability && !pulse) return;
    _capability = index;
    sculpture.setCapability(index);
    if (pulse) sculpture.pulse(index);
    _wake();
    notifyListeners();
  }

  /// `t` in [0, 3]: the section the page is reading, with the fraction between.
  double _scrollProgress() {
    final mid = _scroll + _viewportHeight / 2;
    if (mid <= _centers.first) return 0;
    for (var i = 0; i < _centers.length - 1; i++) {
      if (mid < _centers[i + 1]) {
        final span = _centers[i + 1] - _centers[i];
        return i + (span <= 0 ? 0 : (mid - _centers[i]) / span);
      }
    }
    return (_centers.length - 1).toDouble();
  }

  void _recompute({bool immediate = false}) {
    _target = _scrollProgress();
    if (immediate || _reduced) {
      _display = _target;
      _dark = _target > 2.55;
      _darkAmount = _dark ? 1 : 0;
      _push();
      _syncActive();
      notifyListeners();
      return;
    }
    _wake();
  }

  void _wake() {
    if (_disposed) return;
    if (!_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    }
  }

  void _onTick(Duration elapsed) {
    final raw = _last == Duration.zero
        ? 1 / 60
        : (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    final dt = raw.clamp(.001, .05);

    // Scroll damping, identical in feel to the original's exponential follow.
    final travelling = (_display - _target).abs() > .0001;
    if (travelling) {
      _display += (_target - _display) * (1 - math.exp(-14 * dt));
    } else {
      _display = _target;
    }

    // Hysteresis keeps the page from flickering on the dark threshold.
    final darkTarget = _dark ? _target > 2.42 : _target > 2.55;
    final fading = darkTarget ? _darkAmount < 1 : _darkAmount > 0;
    if (darkTarget != _dark) {
      _dark = darkTarget;
      sculpture.setDark(darkTarget);
    }
    if (fading || darkTarget != (_darkAmount > .5)) {
      final step = dt / .6; // matches the stylesheet's --theme duration
      _darkAmount = (_darkAmount + (darkTarget ? step : -step)).clamp(0.0, 1.0);
    }

    _push();
    _syncActive();
    notifyListeners();

    final settled =
        !travelling &&
        (_darkAmount == 0 || _darkAmount == 1) &&
        _darkAmount == (_dark ? 1 : 0);
    if (settled) _ticker.stop();
  }

  void _push() {
    sculpture.setProgress(_display);
    if (_frames.length == 4) sculpture.setView(frameAt(_display, _frames));
    _pushConnections();
  }

  void _pushConnections() {
    if (_anchors.length != 3) {
      _connectorAlpha = 0;
      return;
    }
    final alpha = _active == 1
        ? math.max(0.0, 1 - (_target - 1).abs() * 3)
        : 0.0;
    _connectorAlpha = alpha;
    sculpture.setConnections(_anchors, alpha);
  }

  void _syncActive() {
    final next = _target.round();
    if (next != _active) _active = next;
  }

  @override
  void dispose() {
    _disposed = true;
    if (_ticker.isActive) _ticker.stop();
    _ticker.dispose();
    super.dispose();
  }
}
