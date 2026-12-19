import 'package:flutter/widgets.dart';

import '../core/theme.dart';
import 'glyphs.dart';
import 'interactive.dart';

/// Connect · Reason · Control. Each tile owns one channel of the object: a
/// hover sends the signal down that blade, a click opens its capability.
class ThreadTile extends StatelessWidget {
  const ThreadTile({
    super.key,
    required this.index,
    required this.name,
    required this.semanticLabel,
    required this.onTap,
    required this.onEnter,
    required this.onExit,
    this.leadingDivider = false,
    this.firstInRow = false,
  });

  final int index;
  final String name;
  final String semanticLabel;
  final VoidCallback onTap;
  final VoidCallback onEnter;
  final VoidCallback onExit;
  final bool leadingDivider;
  final bool firstInRow;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final t = context.type;

    final padH = m.narrow ? 8.0 : (m.compact ? 12.0 : 18.0);
    final gap = m.narrow ? 8.0 : (m.compact ? 10.0 : 12.0);
    final iconSize = m.narrow ? 20.0 : 22.0;
    final left = firstInRow ? (m.narrow ? 0.0 : 2.0) : padH;

    return AxiomInteractive(
      button: false,
      semanticLabel: semanticLabel,
      onTap: onTap,
      onEnter: onEnter,
      onExit: onExit,
      builder: (context, s) {
        return SizedBox(
          height: 64,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.hasBoundedWidth
                  ? constraints.maxWidth
                  : 0.0;
              return Stack(
                children: [
                  // The lit band runs the way the channel flows.
                  Positioned.fill(
                    child: IgnorePointer(
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: s.lit ? 1 : 0),
                        duration: const Duration(milliseconds: 600),
                        curve: Curves.easeOutCubic,
                        builder: (context, v, _) {
                          // A gradient cannot be built on a zero-width box.
                          if (v <= .001) return const SizedBox.shrink();
                          return Align(
                            alignment: Alignment.centerLeft,
                            child: FractionallySizedBox(
                              widthFactor: v.clamp(0, 1),
                              heightFactor: 1,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      c.ink.withValues(alpha: 0),
                                      c.ink.withValues(
                                        alpha: s.pressed ? .05 : .055,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: MagneticSheen(
                      pointer: s.pointer,
                      size: Size(width, 64),
                      color: const Color(0x1A315D87),
                      radiusPx: 180,
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    child: SweepRule(lit: s.lit, color: c.ink, duration: 700),
                  ),
                  if (leadingDivider)
                    Positioned(
                      left: 0,
                      top: 0,
                      bottom: 0,
                      child: SizedBox(
                        width: 1,
                        child: ColoredBox(color: c.line),
                      ),
                    ),
                  Padding(
                    padding: EdgeInsets.only(left: left, right: padH),
                    child: Row(
                      children: [
                        ThreadIcon(
                          index: index,
                          color: c.ink,
                          paper: c.paper,
                          size: iconSize,
                          lit: s.lit,
                          pressed: s.pressed,
                        ),
                        SizedBox(width: gap),
                        Expanded(
                          child: Text(
                            name,
                            style: t.thread,
                            softWrap: false,
                            overflow: TextOverflow.clip,
                          ),
                        ),
                        if (!m.compact)
                          AxiomArrow(
                            color: c.ink,
                            lit: s.lit,
                            opacity: s.lit ? 1 : .45,
                          ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}
