import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// The marks from the original stylesheet, redrawn as painters so they scale
/// and recolour with the type around them. Geometry is copied from the source
/// SVG path data; nothing here is an approximation of a different icon.

class _PathPainter extends CustomPainter {
  const _PathPainter(this.build, this.color, this.strokeWidth, this.viewBox);

  final Path Function() build;
  final Color color;
  final double strokeWidth;
  final Size viewBox;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / viewBox.width, size.height / viewBox.height);
    final paint = Paint()
      ..color = color
      ..isAntiAlias = true;
    paint
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(build(), paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PathPainter old) =>
      old.color != color || old.strokeWidth != strokeWidth;
}

Path _arrowPath() => Path()
  ..moveTo(0, 5)
  ..lineTo(14.2, 5)
  ..moveTo(10, .8)
  ..lineTo(14.2, 5)
  ..lineTo(10, 9.2);

/// The button arrow: two copies of the same mark, the second waiting off to
/// the left, so a hover slides one out and the next one in.
class AxiomArrow extends StatelessWidget {
  const AxiomArrow({
    super.key,
    required this.color,
    this.lit = false,
    this.opacity = 1,
  });

  final Color color;
  final bool lit;
  final double opacity;

  static const Size _box = Size(16, 10);

  @override
  Widget build(BuildContext context) {
    Widget mark(double shift) => AnimatedSlide(
      offset: Offset(shift, 0),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      child: CustomPaint(
        size: _box,
        painter: _PathPainter(_arrowPath, color, 1.3, _box),
      ),
    );
    return Opacity(
      opacity: opacity,
      child: ClipRect(
        child: SizedBox.fromSize(
          size: _box,
          child: Stack(children: [mark(lit ? 1.2 : 0), mark(lit ? 0 : -1.2)]),
        ),
      ),
    );
  }
}

/// The outbound arrow on quiet text links.
class AxiomLinkArrow extends StatelessWidget {
  const AxiomLinkArrow({super.key, required this.color, this.lit = false});

  final Color color;
  final bool lit;

  @override
  Widget build(BuildContext context) {
    return AnimatedSlide(
      offset: lit ? const Offset(.22, -.22) : Offset.zero,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutCubic,
      child: CustomPaint(
        size: const Size(9, 9),
        painter: _PathPainter(
          () => Path()
            ..moveTo(1, 8)
            ..lineTo(8, 1)
            ..moveTo(2.6, 1)
            ..lineTo(8, 1)
            ..lineTo(8, 6.4),
          color,
          1.2,
          const Size(9, 9),
        ),
      ),
    );
  }
}

/// The wordmark's diamond-in-square, which turns a quarter on hover.
class BrandMark extends StatelessWidget {
  const BrandMark({
    super.key,
    required this.color,
    required this.size,
    this.lit = false,
  });

  final Color color;
  final double size;
  final bool lit;

  @override
  Widget build(BuildContext context) {
    return AnimatedRotation(
      turns: lit ? .25 : 0,
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _BrandPainter(color),
        ),
      ),
    );
  }
}

class _BrandPainter extends CustomPainter {
  const _BrandPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24, size.height / 24);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..isAntiAlias = true;
    canvas.drawRect(const Rect.fromLTWH(1.5, 1.5, 21, 21), stroke);
    canvas.save();
    canvas.translate(12, 12);
    canvas.rotate(math.pi / 4);
    canvas.drawRect(
      const Rect.fromLTWH(-4.4, -4.4, 8.8, 8.8),
      Paint()..color = color,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BrandPainter old) => old.color != color;
}

/// Connect, Reason, Control — one mark per channel, each with its own
/// response: the first steps forward, the second turns, the third slides its
/// controls.
class ThreadIcon extends StatelessWidget {
  const ThreadIcon({
    super.key,
    required this.index,
    required this.color,
    required this.paper,
    required this.size,
    this.lit = false,
    this.pressed = false,
  });

  final int index;
  final Color color;
  final Color paper;
  final double size;
  final bool lit;
  final bool pressed;

  @override
  Widget build(BuildContext context) {
    Widget art = SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _ThreadPainter(index, color, paper, lit)),
    );
    if (index == 1) {
      art = AnimatedRotation(
        turns: lit ? .25 : 0,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOutCubic,
        child: art,
      );
    } else if (index == 0) {
      art = AnimatedSlide(
        offset: Offset(lit ? 2 / size : 0, 0),
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOutCubic,
        child: art,
      );
    }
    return AnimatedScale(
      scale: pressed ? .9 : 1,
      duration: Duration(milliseconds: pressed ? 80 : 500),
      curve: Curves.easeOutCubic,
      child: art,
    );
  }
}

class _ThreadPainter extends CustomPainter {
  const _ThreadPainter(this.index, this.color, this.paper, this.lit);

  final int index;
  final Color color;
  final Color paper;
  final bool lit;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24, size.height / 24);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    switch (index) {
      case 0:
        final path = Path()
          ..moveTo(6.2, 6.5)
          ..cubicTo(11.2, 6.5, 11.4, 12, 17.2, 12)
          ..moveTo(6.2, 17.5)
          ..cubicTo(11.2, 17.5, 11.4, 12, 17.2, 12);
        canvas.drawPath(path, stroke);
        canvas.drawCircle(const Offset(4.4, 6.5), 1.8, stroke);
        canvas.drawCircle(const Offset(4.4, 17.5), 1.8, stroke);
        canvas.drawCircle(const Offset(19.4, 12), 2.2, stroke);
      case 1:
        canvas.drawPath(
          Path()
            ..moveTo(12, 2.8)
            ..lineTo(21.2, 12)
            ..lineTo(12, 21.2)
            ..lineTo(2.8, 12)
            ..close(),
          stroke,
        );
        canvas.drawPath(
          Path()
            ..moveTo(12, 7.6)
            ..lineTo(16.4, 12)
            ..lineTo(12, 16.4)
            ..lineTo(7.6, 12)
            ..close(),
          stroke,
        );
      default:
        for (final y in const [6.5, 12.0, 17.5]) {
          canvas.drawLine(Offset(3.5, y), Offset(20.5, y), stroke);
        }
        final knobs = <Offset>[
          Offset(9 + (lit ? 4 : 0), 6.5),
          Offset(15.5 - (lit ? 5 : 0), 12),
          Offset(7 + (lit ? 6 : 0), 17.5),
        ];
        for (final knob in knobs) {
          canvas.drawCircle(knob, 2, Paint()..color = paper);
          canvas.drawCircle(knob, 2, stroke);
        }
    }
  }

  @override
  bool shouldRepaint(_ThreadPainter old) =>
      old.color != color || old.lit != lit || old.paper != paper;
}
