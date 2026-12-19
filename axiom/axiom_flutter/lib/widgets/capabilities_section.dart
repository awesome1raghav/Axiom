import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../core/theme.dart';
import 'interactive.dart';
import 'layout.dart';
import 'sculpture_slot.dart';
import 'type_bits.dart';

/// 03 · Capabilities. Selection is persistent and drives the object: Unify
/// converges, Reason layers itself in depth, Govern squares up. Hover and
/// press stay quieter than the chosen state.
class CapabilitiesSection extends StatelessWidget {
  const CapabilitiesSection({
    super.key,
    required this.height,
    required this.live,
    required this.capability,
    required this.focusNodes,
    required this.onSelect,
    required this.onEnter,
    required this.onExit,
  });

  final double height;
  final bool live;
  final int capability;
  final List<FocusNode> focusNodes;
  final void Function(int index) onSelect;
  final void Function(int index) onEnter;
  final void Function(int index) onExit;

  static const List<(String, String, String, String)> _items = [
    (
      '01',
      'Parts',
      'Study a reference.',
      'Select parts in a sample assembly and see how they fit together. The preview uses a reference diagram and part list.',
    ),
    (
      '02',
      'Ask',
      'Keep the part in context.',
      'Type or dictate a question about a selected part. The sample catalog can describe known parts.',
    ),
    (
      '03',
      'Evidence',
      'Trace each detail.',
      'Review the capture, selected reference and notes together. Sign in to keep a private record of the inspection.',
    ),
  ];

  static const List<String> _figures = [
    'Fig. 03 — Convergence',
    'Fig. 03 — Layered context',
    'Fig. 03 — Bounded state',
  ];

  static const List<String> poses = ['unify', 'reason', 'govern'];

  @override
  Widget build(BuildContext context) {
    final m = context.metrics;
    final t = context.type;

    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const LabelRow(number: '03', name: 'Workspace'),
        SizedBox(height: m.narrow ? 22 : 28),
        Text(
          'One object.\nOne workspace.',
          style: t.displayLg,
          textHeightBehavior: kEvenLeading,
        ),
        SizedBox(height: m.narrow ? 22 : 28),
        _Ledger(
          items: _items,
          capability: capability,
          focusNodes: focusNodes,
          onSelect: onSelect,
          onEnter: onEnter,
          onExit: onExit,
        ),
      ],
    );

    final slot = SculptureSlot(
      pose: poses[capability],
      live: live,
      compact: m.compact,
      minHeight: m.compact ? 0 : m.vh(62),
      height: m.compact ? m.vh(34).clamp(260, 360) : null,
    );

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: height),
      child: Stack(
        children: [
          AxiomWrap(
            child: Padding(
              padding: EdgeInsets.only(
                top: m.compact ? m.header + 24 : 100,
                bottom: m.narrow ? 80 : 96,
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
            child: MicroText(_figures[capability]),
          ),
        ],
      ),
    );
  }
}

class _Ledger extends StatelessWidget {
  const _Ledger({
    required this.items,
    required this.capability,
    required this.focusNodes,
    required this.onSelect,
    required this.onEnter,
    required this.onExit,
  });

  final List<(String, String, String, String)> items;
  final int capability;
  final List<FocusNode> focusNodes;
  final void Function(int index) onSelect;
  final void Function(int index) onEnter;
  final void Function(int index) onExit;

  bool _navigate(int i, LogicalKeyboardKey key) {
    int? next;
    if (key == LogicalKeyboardKey.arrowDown ||
        key == LogicalKeyboardKey.arrowRight) {
      next = (i + 1) % 3;
    } else if (key == LogicalKeyboardKey.arrowUp ||
        key == LogicalKeyboardKey.arrowLeft) {
      next = (i + 2) % 3;
    } else if (key == LogicalKeyboardKey.home) {
      next = 0;
    } else if (key == LogicalKeyboardKey.end) {
      next = 2;
    }
    if (next == null) return false;
    onSelect(next);
    focusNodes[next].requestFocus();
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final m = context.metrics;
    final c = context.colors;
    final t = context.type;

    if (m.compact) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: _CompactTab(
                    number: items[i].$1,
                    name: items[i].$2,
                    open: capability == i,
                    focusNode: focusNodes[i],
                    onTap: () => onSelect(i),
                    onEnter: () => onEnter(i),
                    onExit: () => onExit(i),
                    onKeyNavigate: (key) => _navigate(i, key),
                  ),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 22),
            child: AnimatedSize(
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topLeft,
              child: Text(items[capability].$4, style: t.ledgerBody),
            ),
          ),
        ],
      );
    }

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 640),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Hairline(color: c.ink),
          for (var i = 0; i < items.length; i++)
            _LedgerItem(
              number: items[i].$1,
              name: items[i].$2,
              hint: items[i].$3,
              body: items[i].$4,
              open: capability == i,
              focusNode: focusNodes[i],
              onTap: () => onSelect(i),
              onEnter: () => onEnter(i),
              onExit: () => onExit(i),
              onKeyNavigate: (key) => _navigate(i, key),
            ),
        ],
      ),
    );
  }
}

class _LedgerItem extends StatelessWidget {
  const _LedgerItem({
    required this.number,
    required this.name,
    required this.hint,
    required this.body,
    required this.open,
    required this.focusNode,
    required this.onTap,
    required this.onEnter,
    required this.onExit,
    required this.onKeyNavigate,
  });

  final String number;
  final String name;
  final String hint;
  final String body;
  final bool open;
  final FocusNode focusNode;
  final VoidCallback onTap;
  final VoidCallback onEnter;
  final VoidCallback onExit;
  final bool Function(LogicalKeyboardKey key) onKeyNavigate;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;

    return Stack(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            AxiomInteractive(
              focusNode: focusNode,
              semanticLabel: '$name. $hint',
              onTap: onTap,
              onEnter: onEnter,
              onExit: onExit,
              onKeyNavigate: onKeyNavigate,
              builder: (context, s) {
                final lit = s.lit || open;
                return Padding(
                  padding: const EdgeInsets.only(top: 26, bottom: 24),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      SizedBox(
                        width: 38.4,
                        child: Text(number, style: t.ledgerNum(open)),
                      ),
                      const SizedBox(width: 12),
                      AnimatedSlide(
                        offset: Offset(
                          s.pressed ? .28 : (lit ? .19 : 0),
                          0,
                        ),
                        duration: Duration(milliseconds: s.pressed ? 100 : 500),
                        curve: Curves.easeOutCubic,
                        child: Text(name, style: t.ledgerName),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: context.metrics.ch(18, 12),
                          ),
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              hint,
                              style: t.ledgerHint(s.lit),
                              textAlign: TextAlign.right,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      AnimatedScale(
                        scale: s.pressed ? .8 : 1,
                        duration: const Duration(milliseconds: 300),
                        child: _Sign(open: open, color: c.ink),
                      ),
                    ],
                  ),
                );
              },
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topLeft,
              child: open
                  ? Padding(
                      padding: const EdgeInsets.only(left: 50.4, bottom: 26),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: context.metrics.ch(46, 15),
                        ),
                        child: Text(body, style: t.ledgerBody),
                      ),
                    )
                  : const SizedBox(width: double.infinity, height: 0),
            ),
            Hairline(color: c.ruleWarm),
          ],
        ),
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          child: SweepRule(lit: open, color: c.accent, duration: 550),
        ),
      ],
    );
  }
}

/// The plus that becomes a minus when its row is the live one.
class _Sign extends StatelessWidget {
  const _Sign({required this.open, required this.color});

  final bool open;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 12,
      height: 12,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(width: 12, height: 1, child: ColoredBox(color: color)),
          AnimatedRotation(
            turns: open ? 0 : .25,
            duration: const Duration(milliseconds: 450),
            curve: Curves.easeOutCubic,
            child: SizedBox(
              width: 12,
              height: 1,
              child: ColoredBox(color: color),
            ),
          ),
        ],
      ),
    );
  }
}

/// On a narrow screen selection sits in one row below the object, so all three
/// controls stay in view while it responds.
class _CompactTab extends StatelessWidget {
  const _CompactTab({
    required this.number,
    required this.name,
    required this.open,
    required this.focusNode,
    required this.onTap,
    required this.onEnter,
    required this.onExit,
    required this.onKeyNavigate,
  });

  final String number;
  final String name;
  final bool open;
  final FocusNode focusNode;
  final VoidCallback onTap;
  final VoidCallback onEnter;
  final VoidCallback onExit;
  final bool Function(LogicalKeyboardKey key) onKeyNavigate;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    return AxiomInteractive(
      focusNode: focusNode,
      semanticLabel: name,
      onTap: onTap,
      onEnter: onEnter,
      onExit: onExit,
      onKeyNavigate: onKeyNavigate,
      builder: (context, s) => Stack(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 5),
            decoration: BoxDecoration(
              color: s.lit ? c.paper.withValues(alpha: .4) : null,
              border: Border(bottom: BorderSide(color: c.line, width: 1)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(number, style: t.ledgerNum(open)),
                const SizedBox(height: 9),
                AnimatedScale(
                  scale: s.pressed ? .96 : 1,
                  duration: const Duration(milliseconds: 150),
                  child: Text(name, style: t.ledgerName),
                ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SweepRule(lit: open, color: c.accent, duration: 400),
          ),
        ],
      ),
    );
  }
}
