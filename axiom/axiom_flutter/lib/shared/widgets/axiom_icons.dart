import 'package:flutter/widgets.dart';

/// The app's glyph set, drawn rather than imported.
///
/// Material's icon font does not match the brand's drafting line, and these
/// are the only marks the interface needs. Each glyph is described on a 24-unit
/// grid and stroked, so it stays crisp at any size and inherits colour.
enum AxiomGlyph {
  home,
  scan,
  sessions,
  library,
  settings,
  back,
  forward,
  close,
  search,
  plus,
  check,
  info,
  warning,
  trash,
  chevronRight,
  camera,
  cube,
  evidence,
  voice,
  layers,
  reset,
  share,
}

class AxiomIcon extends StatelessWidget {
  const AxiomIcon(
    this.glyph, {
    super.key,
    this.size = 22,
    required this.color,
    this.strokeWidth = 1.6,
  });

  final AxiomGlyph glyph;
  final double size;
  final Color color;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _GlyphPainter(glyph, color, strokeWidth),
        isComplex: false,
      ),
    );
  }
}

class _GlyphPainter extends CustomPainter {
  _GlyphPainter(this.glyph, this.color, this.strokeWidth);

  final AxiomGlyph glyph;
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.shortestSide / 24;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    canvas.save();
    canvas.scale(unit);
    // Stroke width is given in logical pixels, so undo the grid scale for it.
    stroke.strokeWidth = strokeWidth / unit;

    final path = Path();
    switch (glyph) {
      case AxiomGlyph.home:
        path
          ..moveTo(4, 10.5)
          ..lineTo(12, 4)
          ..lineTo(20, 10.5)
          ..moveTo(6, 10)
          ..lineTo(6, 19.5)
          ..lineTo(18, 19.5)
          ..lineTo(18, 10);
        canvas.drawPath(path, stroke);
      case AxiomGlyph.scan:
        // A capture frame: four corners and a centre mark.
        for (final c in const [
          [4.0, 9.0, 4.0, 5.0, 8.0, 5.0],
          [16.0, 5.0, 20.0, 5.0, 20.0, 9.0],
          [20.0, 15.0, 20.0, 19.0, 16.0, 19.0],
          [8.0, 19.0, 4.0, 19.0, 4.0, 15.0],
        ]) {
          path
            ..moveTo(c[0], c[1])
            ..lineTo(c[2], c[3])
            ..lineTo(c[4], c[5]);
        }
        canvas.drawPath(path, stroke);
        canvas.drawCircle(const Offset(12, 12), 2.6, stroke);
      case AxiomGlyph.sessions:
        path
          ..moveTo(12, 4)
          ..lineTo(20.5, 8.5)
          ..lineTo(12, 13)
          ..lineTo(3.5, 8.5)
          ..close()
          ..moveTo(3.5, 13)
          ..lineTo(12, 17.5)
          ..lineTo(20.5, 13)
          ..moveTo(3.5, 17)
          ..lineTo(12, 21.5)
          ..lineTo(20.5, 17);
        canvas.drawPath(path, stroke);
      case AxiomGlyph.library:
        path
          ..moveTo(5, 5)
          ..lineTo(11, 5)
          ..lineTo(11, 19.5)
          ..lineTo(5, 19.5)
          ..close()
          ..moveTo(13, 5)
          ..lineTo(19, 5)
          ..lineTo(19, 19.5)
          ..lineTo(13, 19.5)
          ..close()
          ..moveTo(5, 9.5)
          ..lineTo(11, 9.5)
          ..moveTo(13, 9.5)
          ..lineTo(19, 9.5);
        canvas.drawPath(path, stroke);
      case AxiomGlyph.settings:
        path
          ..moveTo(4, 8)
          ..lineTo(20, 8)
          ..moveTo(4, 16)
          ..lineTo(20, 16);
        canvas.drawPath(path, stroke);
        canvas.drawCircle(const Offset(9.5, 8), 2.4, stroke);
        canvas.drawCircle(const Offset(15, 16), 2.4, stroke);
      case AxiomGlyph.back:
        path
          ..moveTo(14.5, 5)
          ..lineTo(7.5, 12)
          ..lineTo(14.5, 19);
        canvas.drawPath(path, stroke);
      case AxiomGlyph.chevronRight:
        path
          ..moveTo(9.5, 5)
          ..lineTo(16.5, 12)
          ..lineTo(9.5, 19);
        canvas.drawPath(path, stroke);
      case AxiomGlyph.forward:
        path
          ..moveTo(4, 12)
          ..lineTo(19.5, 12)
          ..moveTo(13.5, 6)
          ..lineTo(19.5, 12)
          ..lineTo(13.5, 18);
        canvas.drawPath(path, stroke);
      case AxiomGlyph.close:
        path
          ..moveTo(6, 6)
          ..lineTo(18, 18)
          ..moveTo(18, 6)
          ..lineTo(6, 18);
        canvas.drawPath(path, stroke);
      case AxiomGlyph.search:
        canvas.drawCircle(const Offset(11, 11), 6.2, stroke);
        path
          ..moveTo(15.6, 15.6)
          ..lineTo(20, 20);
        canvas.drawPath(path, stroke);
      case AxiomGlyph.plus:
        path
          ..moveTo(12, 5)
          ..lineTo(12, 19)
          ..moveTo(5, 12)
          ..lineTo(19, 12);
        canvas.drawPath(path, stroke);
      case AxiomGlyph.check:
        path
          ..moveTo(5, 12.5)
          ..lineTo(10, 17.5)
          ..lineTo(19, 6.5);
        canvas.drawPath(path, stroke);
      case AxiomGlyph.info:
        canvas.drawCircle(const Offset(12, 12), 8, stroke);
        path
          ..moveTo(12, 11)
          ..lineTo(12, 16.5);
        canvas.drawPath(path, stroke);
        canvas.drawCircle(const Offset(12, 7.8), 1.05, fill);
      case AxiomGlyph.warning:
        path
          ..moveTo(12, 4)
          ..lineTo(21, 19.5)
          ..lineTo(3, 19.5)
          ..close()
          ..moveTo(12, 10)
          ..lineTo(12, 14.5);
        canvas.drawPath(path, stroke);
        canvas.drawCircle(const Offset(12, 17.2), 1.05, fill);
      case AxiomGlyph.trash:
        path
          ..moveTo(4.5, 7)
          ..lineTo(19.5, 7)
          ..moveTo(9.5, 7)
          ..lineTo(9.5, 4.5)
          ..lineTo(14.5, 4.5)
          ..lineTo(14.5, 7)
          ..moveTo(6.5, 7)
          ..lineTo(7.5, 20)
          ..lineTo(16.5, 20)
          ..lineTo(17.5, 7)
          ..moveTo(10.5, 10.5)
          ..lineTo(10.8, 16.5)
          ..moveTo(13.5, 10.5)
          ..lineTo(13.2, 16.5);
        canvas.drawPath(path, stroke);
      case AxiomGlyph.camera:
        path
          ..moveTo(3.5, 8.5)
          ..lineTo(8, 8.5)
          ..lineTo(9.5, 5.5)
          ..lineTo(14.5, 5.5)
          ..lineTo(16, 8.5)
          ..lineTo(20.5, 8.5)
          ..lineTo(20.5, 19)
          ..lineTo(3.5, 19)
          ..close();
        canvas.drawPath(path, stroke);
        canvas.drawCircle(const Offset(12, 13.5), 3.6, stroke);
      case AxiomGlyph.cube:
        path
          ..moveTo(12, 3.5)
          ..lineTo(20.5, 8)
          ..lineTo(20.5, 17)
          ..lineTo(12, 21.5)
          ..lineTo(3.5, 17)
          ..lineTo(3.5, 8)
          ..close()
          ..moveTo(3.5, 8)
          ..lineTo(12, 12.5)
          ..lineTo(20.5, 8)
          ..moveTo(12, 12.5)
          ..lineTo(12, 21.5);
        canvas.drawPath(path, stroke);
      case AxiomGlyph.evidence:
        path
          ..moveTo(6, 3.5)
          ..lineTo(18, 3.5)
          ..lineTo(18, 20.5)
          ..lineTo(6, 20.5)
          ..close()
          ..moveTo(9, 8.5)
          ..lineTo(15, 8.5)
          ..moveTo(9, 12)
          ..lineTo(15, 12)
          ..moveTo(9, 15.5)
          ..lineTo(12.5, 15.5);
        canvas.drawPath(path, stroke);
      case AxiomGlyph.voice:
        path
          ..moveTo(9.5, 6)
          ..cubicTo(9.5, 4.6, 10.6, 3.5, 12, 3.5)
          ..cubicTo(13.4, 3.5, 14.5, 4.6, 14.5, 6)
          ..lineTo(14.5, 12)
          ..cubicTo(14.5, 13.4, 13.4, 14.5, 12, 14.5)
          ..cubicTo(10.6, 14.5, 9.5, 13.4, 9.5, 12)
          ..close()
          ..moveTo(6, 11.5)
          ..cubicTo(6, 15, 8.7, 17.5, 12, 17.5)
          ..cubicTo(15.3, 17.5, 18, 15, 18, 11.5)
          ..moveTo(12, 17.5)
          ..lineTo(12, 20.5);
        canvas.drawPath(path, stroke);
      case AxiomGlyph.layers:
        path
          ..moveTo(12, 3.5)
          ..lineTo(20.5, 8)
          ..lineTo(12, 12.5)
          ..lineTo(3.5, 8)
          ..close()
          ..moveTo(3.5, 12.5)
          ..lineTo(12, 17)
          ..lineTo(20.5, 12.5)
          ..moveTo(3.5, 16.5)
          ..lineTo(12, 21)
          ..lineTo(20.5, 16.5);
        canvas.drawPath(path, stroke);
      case AxiomGlyph.reset:
        path
          ..moveTo(5, 12)
          ..cubicTo(5, 8.1, 8.1, 5, 12, 5)
          ..cubicTo(15.9, 5, 19, 8.1, 19, 12)
          ..cubicTo(19, 15.9, 15.9, 19, 12, 19)
          ..cubicTo(9.4, 19, 7.2, 17.6, 6, 15.5)
          ..moveTo(5, 5.5)
          ..lineTo(5, 10)
          ..lineTo(9.5, 10);
        canvas.drawPath(path, stroke);
      case AxiomGlyph.share:
        path
          ..moveTo(12, 15.5)
          ..lineTo(12, 3.5)
          ..moveTo(8, 7.5)
          ..lineTo(12, 3.5)
          ..lineTo(16, 7.5)
          ..moveTo(5.5, 12.5)
          ..lineTo(5.5, 20.5)
          ..lineTo(18.5, 20.5)
          ..lineTo(18.5, 12.5);
        canvas.drawPath(path, stroke);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GlyphPainter old) =>
      old.glyph != glyph ||
      old.color != color ||
      old.strokeWidth != strokeWidth;
}
