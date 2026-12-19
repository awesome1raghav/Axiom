import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../core/theme.dart';
import '../services/access_service.dart';
import 'access_form.dart';
import 'header.dart';
import 'interactive.dart';
import 'layout.dart';
import 'sculpture_slot.dart';
import 'type_bits.dart';

/// 04 · Invitation. The page has crossed to obsidian; the object reassembles
/// as a monument and the only remaining action is to begin.
class BeginSection extends StatelessWidget {
  const BeginSection({
    super.key,
    required this.height,
    required this.live,
    required this.service,
    required this.emailFocus,
    required this.onNavigate,
    required this.onHome,
  });

  final double height;
  final bool live;
  final AccessService service;
  final FocusNode emailFocus;
  final void Function(int section) onNavigate;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    final m = context.metrics;
    final t = context.type;

    final side = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: m.compact ? double.infinity : 390),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Leave your email to request preview access.',
            style: m.compact ? t.ledeMuted : t.lede,
          ),
          const SizedBox(height: 22),
          AccessForm(service: service, focusNode: emailFocus),
        ],
      ),
    );

    final title = Text(
      'Begin.',
      style: t.displayXxl,
      textHeightBehavior: kEvenLeading,
    );

    final slot = SculptureSlot(
      pose: 'resolved',
      live: live,
      compact: m.compact,
      minHeight: m.compact ? 0 : m.vh(64),
      height: m.compact ? m.vh(30).clamp(200, 360) : null,
    );

    final body = m.compact
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const LabelRow(number: '04', name: 'Contact'),
              if (!live) ...[
                const SizedBox(height: 8),
                slot,
                const SizedBox(height: 12),
              ] else
                const SizedBox(height: 24),
              title,
              const SizedBox(height: 28),
              side,
            ],
          )
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 5,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const LabelRow(number: '04', name: 'Contact'),
                    SizedBox(height: m.vh(9).clamp(32, 96)),
                    title,
                    const SizedBox(height: 36),
                    side,
                  ],
                ),
              ),
              const Spacer(flex: 1),
              Expanded(flex: 6, child: slot),
            ],
          );

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: height),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(minHeight: math.max(0, height - 84)),
            child: AxiomWrap(
              child: Padding(
                padding: EdgeInsets.only(
                  top: m.compact ? m.header + 24 : 112,
                  bottom: m.beginPadBottom,
                ),
                child: body,
              ),
            ),
          ),
          SiteFooter(onNavigate: onNavigate, onHome: onHome),
        ],
      ),
    );
  }
}

class SiteFooter extends StatelessWidget {
  const SiteFooter({super.key, required this.onNavigate, required this.onHome});

  final void Function(int section) onNavigate;
  final VoidCallback onHome;

  static const List<(String, int)> _links = [
    ('How it works', 1),
    ('Workspace', 2),
    ('Contact', 3),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;

    final nav = Wrap(
      spacing: m.narrow ? 22 : 32,
      children: [
        for (final (label, index) in _links)
          _FooterLink(label: label, onTap: () => onNavigate(index)),
      ],
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: c.line, width: 1)),
      ),
      child: AxiomWrap(
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 84),
          child: Padding(
            padding: EdgeInsets.only(top: m.narrow ? 18 : 14, bottom: 14),
            child: m.compact
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Wrap(
                        spacing: 24,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          BrandWord(onTap: onHome, small: true),
                          const MicroText('© 2026 Axiom Systems'),
                        ],
                      ),
                      const SizedBox(height: 4),
                      nav,
                    ],
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      BrandWord(onTap: onHome, small: true),
                      nav,
                      const MicroText('© 2026 Axiom Systems'),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _FooterLink extends StatelessWidget {
  const _FooterLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    return AxiomInteractive(
      button: false,
      semanticLabel: label,
      onTap: onTap,
      builder: (context, s) => SizedBox(
        height: 44,
        child: Align(
          child: Text(
            label.toUpperCase(),
            style: t.footerLink(
              s.pressed ? c.soft : (s.lit ? c.ink : c.muted),
            ),
            softWrap: false,
          ),
        ),
      ),
    );
  }
}
