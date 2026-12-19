import 'package:flutter/widgets.dart';

import '../core/theme.dart';

/// `.eyebrow` — a signal dot that breathes, the section's name, and a rule
/// that draws itself once on arrival.
class Eyebrow extends StatefulWidget {
  const Eyebrow({super.key, required this.text, required this.animate});

  final String text;
  final bool animate;

  @override
  State<Eyebrow> createState() => _EyebrowState();
}

class _EyebrowState extends State<Eyebrow> with TickerProviderStateMixin {
  late final AnimationController _beacon = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  );
  late final AnimationController _draw = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void initState() {
    super.initState();
    if (widget.animate) {
      _beacon.repeat();
      _draw.forward();
    } else {
      _draw.value = 1;
    }
  }

  @override
  void didUpdateWidget(Eyebrow old) {
    super.didUpdateWidget(old);
    if (widget.animate && !_beacon.isAnimating) {
      _beacon.repeat();
      _draw.forward();
    } else if (!widget.animate && _beacon.isAnimating) {
      _beacon.stop();
      _draw.value = 1;
    }
  }

  @override
  void dispose() {
    _beacon.dispose();
    _draw.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedBuilder(
          animation: _beacon,
          builder: (context, _) {
            final phase = (_beacon.value / .6).clamp(0.0, 1.0);
            return SizedBox(
              width: 7,
              height: 7,
              child: CustomPaint(painter: _BeaconPainter(c.accent, phase)),
            );
          },
        ),
        const SizedBox(width: 14),
        Flexible(child: Text(widget.text.toUpperCase(), style: t.eyebrow)),
        const SizedBox(width: 14),
        AnimatedBuilder(
          animation: _draw,
          builder: (context, _) => SizedBox(
            width: 56 * Curves.easeOutCubic.transform(_draw.value),
            height: 1,
            child: ColoredBox(
              color: AxiomPalette.titanium.withValues(alpha: .7),
            ),
          ),
        ),
      ],
    );
  }
}

class _BeaconPainter extends CustomPainter {
  const _BeaconPainter(this.color, this.phase);

  final Color color;
  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    if (phase < 1) {
      canvas.drawCircle(
        centre,
        3.5 + 9 * phase,
        Paint()..color = color.withValues(alpha: .28 * (1 - phase)),
      );
    }
    canvas.drawCircle(centre, 3.5, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_BeaconPainter old) =>
      old.phase != phase || old.color != color;
}

/// `.label` — the chapter number, a short rule and the chapter name.
class LabelRow extends StatelessWidget {
  const LabelRow({super.key, required this.number, required this.name});

  final String number;
  final String name;

  @override
  Widget build(BuildContext context) {
    final t = context.type;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(number, style: t.labelNum),
        const SizedBox(width: 14),
        SizedBox(
          width: 40,
          height: 1,
          child: ColoredBox(color: AxiomPalette.titanium.withValues(alpha: .7)),
        ),
        const SizedBox(width: 14),
        Text(name.toUpperCase(), style: t.label, softWrap: false),
      ],
    );
  }
}

/// `.micro` — the small tracked caption used for figure notes and the foot.
class MicroText extends StatelessWidget {
  const MicroText(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text.toUpperCase(), style: context.type.micro, softWrap: false);
}

/// The hero's scroll cue: a single lit pixel travelling down a hairline.
class ScrollCue extends StatefulWidget {
  const ScrollCue({super.key, required this.animate});

  final bool animate;

  @override
  State<ScrollCue> createState() => _ScrollCueState();
}

class _ScrollCueState extends State<ScrollCue>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );

  @override
  void initState() {
    super.initState();
    if (widget.animate) _c.repeat();
  }

  @override
  void didUpdateWidget(ScrollCue old) {
    super.didUpdateWidget(old);
    if (widget.animate && !_c.isAnimating) {
      _c.repeat();
    } else if (!widget.animate && _c.isAnimating) {
      _c.stop();
      _c.value = 0;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SizedBox(
      width: 1,
      height: 28,
      child: ClipRect(
        child: Stack(
          children: [
            Positioned.fill(child: ColoredBox(color: c.line)),
            AnimatedBuilder(
              animation: _c,
              builder: (context, _) {
                // -100% to 0 over the first 55%, then on to +100%.
                final v = _c.value;
                final shift = v < .55 ? -1 + v / .55 : (v - .55) / .45;
                return Transform.translate(
                  offset: Offset(0, shift * 28),
                  child: SizedBox(
                    width: 1,
                    height: 28,
                    child: ColoredBox(color: c.ink),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
