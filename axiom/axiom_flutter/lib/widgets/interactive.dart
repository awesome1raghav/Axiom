import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Shared behaviour for every control: hover, focus, press and the pointer
/// position that drives the magnetic highlight. Keyboard activation goes
/// through the same path as a tap, so nothing is mouse-only.
class AxiomInteractive extends StatefulWidget {
  const AxiomInteractive({
    super.key,
    required this.builder,
    this.onTap,
    this.onEnter,
    this.onExit,
    this.semanticLabel,
    this.button = true,
    this.focusNode,
    this.cursor = SystemMouseCursors.click,
    this.onKeyNavigate,
  });

  final Widget Function(BuildContext context, AxiomInteractionState state)
  builder;
  final VoidCallback? onTap;

  /// Fired when the control becomes live by pointer or focus, and when it
  /// stops being live — what the sculpture's signal pulse listens to.
  final VoidCallback? onEnter;
  final VoidCallback? onExit;

  final String? semanticLabel;
  final bool button;
  final FocusNode? focusNode;
  final MouseCursor cursor;
  final bool Function(LogicalKeyboardKey key)? onKeyNavigate;

  @override
  State<AxiomInteractive> createState() => _AxiomInteractiveState();
}

class AxiomInteractionState {
  const AxiomInteractionState({
    required this.hovered,
    required this.focused,
    required this.pressed,
    required this.pointer,
  });

  final bool hovered;
  final bool focused;
  final bool pressed;

  /// Local pointer position, or null when the pointer is elsewhere.
  final Offset? pointer;

  bool get lit => hovered || focused;
}

class _AxiomInteractiveState extends State<AxiomInteractive> {
  bool _hovered = false;
  bool _focused = false;
  bool _pressed = false;
  Offset? _pointer;
  bool _live = false;

  void _syncLive() {
    final next = _hovered || _focused;
    if (next == _live) return;
    _live = next;
    (next ? widget.onEnter : widget.onExit)?.call();
  }

  @override
  Widget build(BuildContext context) {
    final child = widget.builder(
      context,
      AxiomInteractionState(
        hovered: _hovered,
        focused: _focused,
        pressed: _pressed,
        pointer: _pointer,
      ),
    );

    return Semantics(
      label: widget.semanticLabel,
      button: widget.button,
      link: !widget.button,
      container: true,
      child: Focus(
        focusNode: widget.focusNode,
        onFocusChange: (value) {
          setState(() => _focused = value);
          _syncLive();
        },
        onKeyEvent: (node, event) {
          if (event is! KeyDownEvent) return KeyEventResult.ignored;
          if (widget.onKeyNavigate?.call(event.logicalKey) ?? false) {
            return KeyEventResult.handled;
          }
          if (event.logicalKey == LogicalKeyboardKey.enter ||
              event.logicalKey == LogicalKeyboardKey.space) {
            widget.onTap?.call();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: MouseRegion(
          cursor: widget.cursor,
          onEnter: (event) {
            setState(() {
              _hovered = true;
              _pointer = event.localPosition;
            });
            _syncLive();
          },
          onHover: (event) {
            if (event.kind != PointerDeviceKind.mouse) return;
            setState(() => _pointer = event.localPosition);
          },
          onExit: (_) {
            setState(() {
              _hovered = false;
              _pointer = null;
            });
            _syncLive();
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (_) => setState(() => _pressed = true),
            onTapUp: (_) => setState(() => _pressed = false),
            onTapCancel: () => setState(() => _pressed = false),
            onTap: widget.onTap,
            child: child,
          ),
        ),
      ),
    );
  }
}

/// A specular highlight that tracks the pointer across a control. Only the
/// light moves: the box, and so the hit area, stays exactly where it was.
class MagneticSheen extends StatelessWidget {
  const MagneticSheen({
    super.key,
    required this.pointer,
    required this.size,
    required this.color,
    this.radiusPx = 120,
  });

  final Offset? pointer;
  final Size size;
  final Color color;
  final double radiusPx;

  @override
  Widget build(BuildContext context) {
    if (pointer == null || size.width < 1 || size.height < 1) {
      return const SizedBox.shrink();
    }
    final shortest = math.min(size.width, size.height);
    final alignment = Alignment(
      (pointer!.dx / size.width) * 2 - 1,
      (pointer!.dy / size.height) * 2 - 1,
    );
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: alignment,
            radius: radiusPx / math.max(shortest, 1),
            colors: [color, color.withValues(alpha: 0)],
            stops: const [0, .68],
          ),
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

/// The press response: the surface compresses inward rather than the box
/// shifting under the finger.
class PressInset extends StatelessWidget {
  const PressInset({super.key, required this.pressed, required this.radius});

  final bool pressed;
  final BorderRadius radius;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedOpacity(
        opacity: pressed ? 1 : 0,
        duration: Duration(milliseconds: pressed ? 60 : 350),
        curve: Curves.easeOutCubic,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x52000000), Color(0x00000000)],
              stops: [0, .28],
            ),
          ),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

/// A fill that sweeps in from the left and retreats to the right, as the
/// stylesheet's `transform-origin` flip does.
class SweepFill extends StatelessWidget {
  const SweepFill({
    super.key,
    required this.lit,
    required this.color,
    this.duration = 500,
  });

  final bool lit;
  final Color color;
  final int duration;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: lit ? 1 : 0),
        duration: Duration(milliseconds: duration),
        curve: Curves.easeOutCubic,
        builder: (context, value, _) => Align(
          alignment: lit ? Alignment.centerLeft : Alignment.centerRight,
          child: FractionallySizedBox(
            widthFactor: value.clamp(0, 1),
            heightFactor: 1,
            child: ColoredBox(color: color),
          ),
        ),
      ),
    );
  }
}

/// A one-pixel rule that draws from one end, used under navigation and links.
class SweepRule extends StatelessWidget {
  const SweepRule({
    super.key,
    required this.lit,
    required this.color,
    this.thickness = 1,
    this.duration = 350,
    this.scale = 1,
  });

  final bool lit;
  final Color color;
  final double thickness;
  final int duration;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: lit ? scale : 0),
        duration: Duration(milliseconds: duration),
        curve: Curves.easeOutCubic,
        builder: (context, value, _) => Align(
          alignment: lit ? Alignment.centerLeft : Alignment.centerRight,
          child: FractionallySizedBox(
            widthFactor: value.clamp(0, 1),
            child: SizedBox(
              height: thickness,
              child: ColoredBox(color: color),
            ),
          ),
        ),
      ),
    );
  }
}
