import 'package:flutter/widgets.dart';

import '../core/theme.dart';
import 'glyphs.dart';
import 'interactive.dart';

enum AxiomButtonKind { solid, line }

/// The pill control. Height, padding, tracking and the hover sweep are the
/// stylesheet's values; the arrow runs the way the action goes.
class AxiomButton extends StatelessWidget {
  const AxiomButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.kind = AxiomButtonKind.solid,
    this.small = false,
    this.enabled = true,
    this.minWidth,
    this.busy = false,
    this.semanticLabel,
  });

  final String label;
  final VoidCallback? onPressed;
  final AxiomButtonKind kind;
  final bool small;
  final bool enabled;
  final double? minWidth;
  final bool busy;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final t = context.type;

    final height = small ? 44.0 : 54.0;
    final padLeft = small ? (m.narrow ? 16.0 : 20.0) : 28.0;
    final padRight = small ? (m.narrow ? 16.0 : 18.0) : 26.0;
    final gap = small ? 12.0 : 14.0;
    final radius = BorderRadius.circular(999);

    return Opacity(
      opacity: enabled ? 1 : .45,
      child: AxiomInteractive(
        semanticLabel: semanticLabel ?? label,
        cursor: enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.forbidden,
        onTap: enabled ? onPressed : null,
        builder: (context, s) {
          final lit = enabled && s.lit;
          final solid = kind == AxiomButtonKind.solid;

          // Resting and swept colours, including the inversion on obsidian.
          final baseFill = solid ? c.ink : const Color(0x00000000);
          final sweepFill = solid
              ? (c.isDark ? const Color(0xFFFFFFFF) : AxiomPalette.graphite)
              : c.ink;
          final restText = solid ? c.paper : c.ink;
          final litText = solid
              ? (c.isDark ? AxiomPalette.obsidian : c.paper)
              : c.paper;
          final textColor = lit ? litText : restText;

          return LayoutBuilder(
            builder: (context, constraints) {
              final size = Size(
                constraints.hasBoundedWidth ? constraints.maxWidth : 0,
                height,
              );
              return Container(
                height: height,
                constraints: BoxConstraints(minWidth: minWidth ?? 0),
                decoration: BoxDecoration(
                  color: baseFill,
                  borderRadius: radius,
                  border: Border.all(color: c.ink, width: 1),
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  fit: StackFit.passthrough,
                  children: [
                    Positioned.fill(
                      child: SweepFill(lit: lit, color: sweepFill),
                    ),
                    if (solid)
                      Positioned.fill(
                        child: MagneticSheen(
                          pointer: s.pointer,
                          size: Size(size.width, height),
                          color: c.isDark
                              ? const Color(0x33111318)
                              : const Color(0x38AAB2BC),
                          radiusPx: 150,
                        ),
                      ),
                    Positioned.fill(
                      child: MagneticSheen(
                        pointer: s.pointer,
                        size: Size(size.width, height),
                        color: const Color(0x2BFFFFFF),
                      ),
                    ),
                    Positioned.fill(
                      child: PressInset(pressed: s.pressed, radius: radius),
                    ),
                    Padding(
                      padding: EdgeInsets.only(left: padLeft, right: padRight),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Text(
                              label,
                              maxLines: 1,
                              overflow: TextOverflow.clip,
                              softWrap: false,
                              style: t.button(textColor, small: small),
                            ),
                          ),
                          SizedBox(width: gap),
                          AnimatedSlide(
                            offset: Offset(s.pressed ? .19 : 0, 0),
                            duration: Duration(
                              milliseconds: s.pressed ? 80 : 350,
                            ),
                            curve: Curves.easeOutCubic,
                            child: AxiomArrow(
                              color: textColor,
                              lit: lit || busy,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

/// The quiet text link: a resting rule that a darker one draws over.
class AxiomTextLink extends StatelessWidget {
  const AxiomTextLink({
    super.key,
    required this.label,
    required this.onPressed,
    this.semanticLabel,
  });

  final String label;
  final VoidCallback onPressed;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    return AxiomInteractive(
      button: false,
      semanticLabel: semanticLabel ?? label,
      onTap: onPressed,
      builder: (context, s) {
        final color = s.pressed ? c.muted : c.ink;
        return SizedBox(
          height: 44,
          child: Stack(
            children: [
              Align(
                alignment: Alignment.center,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(label, style: t.button(color), softWrap: false),
                    const SizedBox(width: 10),
                    AxiomLinkArrow(color: color, lit: s.lit),
                  ],
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 11,
                child: SizedBox(height: 1, child: ColoredBox(color: c.line)),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 11,
                child: SweepRule(lit: s.lit, color: c.ink, duration: 400),
              ),
            ],
          ),
        );
      },
    );
  }
}
