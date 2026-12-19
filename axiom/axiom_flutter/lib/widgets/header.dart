import 'package:flutter/widgets.dart';

import '../core/theme.dart';
import 'buttons.dart';
import 'glyphs.dart';
import 'interactive.dart';
import 'layout.dart';

/// The fixed header. It keeps one height and a solid page-coloured ground, so
/// a heading never blurs or washes out as it passes beneath.
class SiteHeader extends StatelessWidget {
  const SiteHeader({
    super.key,
    required this.activeIndex,
    required this.onNavigate,
    required this.onOpenPreview,
    required this.onHome,
  });

  final int activeIndex;
  final void Function(int section) onNavigate;
  final VoidCallback onOpenPreview;
  final VoidCallback onHome;

  static const List<String> _labels = ['How it works', 'Workspace', 'Contact'];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;

    return SizedBox(
      height: m.header,
      child: ColoredBox(
        color: c.paper,
        child: AxiomWrap(
          child: Stack(
            alignment: Alignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  BrandWord(onTap: onHome),
                  AxiomButton(
                    label: 'Try AXIOM',
                    kind: AxiomButtonKind.line,
                    small: true,
                    onPressed: onOpenPreview,
                  ),
                ],
              ),
              if (!m.compact)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < _labels.length; i++) ...[
                      if (i > 0) SizedBox(width: _navGap(m.w)),
                      _NavLink(
                        label: _labels[i],
                        current: activeIndex == i + 1,
                        onTap: () => onNavigate(i + 1),
                      ),
                    ],
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  static double _navGap(double width) {
    final preferred = width * .032;
    return preferred.clamp(20.0, 52.0);
  }
}

class BrandWord extends StatelessWidget {
  const BrandWord({super.key, required this.onTap, this.small = false});

  final VoidCallback onTap;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    return AxiomInteractive(
      button: false,
      semanticLabel: 'Axiom, back to top',
      onTap: onTap,
      builder: (context, s) => SizedBox(
        height: 44,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            BrandMark(
              color: c.ink,
              size: small ? 18 : 22,
              lit: s.lit || s.pressed,
            ),
            const SizedBox(width: 12),
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Text('AXIOM', style: t.brandWord(small: small)),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavLink extends StatelessWidget {
  const _NavLink({
    required this.label,
    required this.current,
    required this.onTap,
  });

  final String label;
  final bool current;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    return AxiomInteractive(
      button: false,
      semanticLabel: label,
      onTap: onTap,
      builder: (context, s) {
        final lit = s.lit || current;
        final color = s.pressed ? c.soft : (lit ? c.ink : c.muted);
        return SizedBox(
          height: 44,
          child: Stack(
            children: [
              Align(
                child: Text(
                  label.toUpperCase(),
                  style: t.navLink(color),
                  softWrap: false,
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 10,
                child: SweepRule(
                  lit: lit,
                  color: current ? c.accent : color,
                  thickness: current ? 2 : 1,
                  scale: s.pressed ? .4 : 1,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// The right-hand section index. Hidden below 1180, exactly as before.
class SectionIndexRail extends StatelessWidget {
  const SectionIndexRail({
    super.key,
    required this.activeIndex,
    required this.onNavigate,
  });

  final int activeIndex;
  final void Function(int section) onNavigate;

  static const List<String> _names = [
    'Introduction',
    'How it works',
    'Workspace',
    'Contact',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 0; i < _names.length; i++)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : 2),
            child: _Tick(
              name: _names[i],
              current: activeIndex == i,
              onTap: () => onNavigate(i),
            ),
          ),
      ],
    );
  }
}

class _Tick extends StatelessWidget {
  const _Tick({required this.name, required this.current, required this.onTap});

  final String name;
  final bool current;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AxiomInteractive(
      button: false,
      semanticLabel: name,
      onTap: onTap,
      builder: (context, s) {
        final width = current
            ? 28.0
            : s.pressed
            ? 12.0
            : s.lit
            ? 18.0
            : 10.0;
        final color = current
            ? c.accent
            : s.lit
            ? c.ink
            : c.soft;
        return SizedBox(
          width: 32,
          height: 22,
          child: Align(
            alignment: Alignment.centerRight,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 450),
              curve: Curves.easeOutCubic,
              width: width,
              height: 1,
              color: color,
            ),
          ),
        );
      },
    );
  }
}
