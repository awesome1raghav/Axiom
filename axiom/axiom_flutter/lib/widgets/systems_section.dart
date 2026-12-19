import 'package:flutter/widgets.dart';

import '../core/theme.dart';
import 'layout.dart';
import 'sculpture_slot.dart';
import 'type_bits.dart';

/// 02 · Connected systems. The object opens here, and the three connector
/// curves tie each of its components to the layer it carries.
class SystemsSection extends StatelessWidget {
  const SystemsSection({
    super.key,
    required this.height,
    required this.live,
    required this.rowKeys,
  });

  final double height;
  final bool live;
  final List<GlobalKey> rowKeys;

  static const List<(String, String, String)> _layers = [
    ('01', 'Capture', 'Take a photo or use a sample'),
    ('02', 'Match', 'Choose a reference manually'),
    ('03', 'Inspect', 'Explore parts and evidence'),
  ];

  @override
  Widget build(BuildContext context) {
    final m = context.metrics;
    final t = context.type;

    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const LabelRow(number: '02', name: 'How it works'),
        const SizedBox(height: 28),
        Text(
          'From object\nto evidence.',
          style: t.displayLg,
          textHeightBehavior: kEvenLeading,
        ),
        const SizedBox(height: 28),
        Text(
          'Inspect an object in front of you or try a sample.',
          style: t.ledeMuted,
        ),
        const SizedBox(height: 48),
        _Strata(rowKeys: rowKeys, layers: _layers),
      ],
    );

    final slot = SculptureSlot(
      pose: 'open',
      live: live,
      compact: m.compact,
      minHeight: m.compact ? 0 : m.vh(62),
      height: m.compact ? m.vh(40).clamp(240, 440) : null,
    );

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: height),
      child: Stack(
        children: [
          AxiomWrap(
            child: Padding(
              padding: EdgeInsets.only(
                top: m.compact ? m.header + 24 : 100,
                bottom: m.compact ? 96 : 96,
              ),
              child: m.compact
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (!live) ...[slot, const SizedBox(height: 12)],
                        copy,
                      ],
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(flex: 5, child: copy),
                        const Spacer(flex: 1),
                        Expanded(flex: 6, child: slot),
                      ],
                    ),
            ),
          ),
          Positioned(
            left: m.pad,
            bottom: m.compact ? 40 : 48,
            child: const MicroText('Fig. 02 — Continuum, open form'),
          ),
        ],
      ),
    );
  }
}

class _Strata extends StatelessWidget {
  const _Strata({required this.rowKeys, required this.layers});

  final List<GlobalKey> rowKeys;
  final List<(String, String, String)> layers;

  @override
  Widget build(BuildContext context) {
    final m = context.metrics;
    final c = context.colors;
    final t = context.type;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Hairline(color: c.ruleWarm),
        for (var i = 0; i < layers.length; i++)
          Container(
            key: rowKeys[i],
            padding: EdgeInsets.symmetric(vertical: m.narrow ? 16 : 18),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: c.ruleWarm, width: 1)),
            ),
            child: m.compact
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _Name(number: layers[i].$1, name: layers[i].$2),
                      const SizedBox(height: 4),
                      Text(layers[i].$3, style: t.strataBody),
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 136,
                        child: _Name(number: layers[i].$1, name: layers[i].$2),
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        child: CustomPaint(
                          size: const Size(double.infinity, 1),
                          painter: _DashPainter(c.line),
                        ),
                      ),
                      const SizedBox(width: 18),
                      Text(
                        layers[i].$3,
                        style: t.strataBody,
                        textAlign: TextAlign.right,
                      ),
                    ],
                  ),
          ),
      ],
    );
  }
}

class _Name extends StatelessWidget {
  const _Name({required this.number, required this.name});

  final String number;
  final String name;

  @override
  Widget build(BuildContext context) {
    final t = context.type;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(number, style: t.strataNum),
        const SizedBox(width: 12),
        Text(name, style: t.strataName),
      ],
    );
  }
}

/// The dotted leader between a layer's name and what it holds.
class _DashPainter extends CustomPainter {
  const _DashPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (var x = 0.0; x < size.width; x += 7) {
      canvas.drawLine(Offset(x, .5), Offset(x + 3, .5), paint);
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.color != color;
}
