import 'package:flutter/widgets.dart';

import '../../app/routes.dart';
import '../../app/tokens.dart';
import '../../widgets/interactive.dart';
import 'axiom_icons.dart';

const Map<AxiomTab, AxiomGlyph> _tabGlyphs = {
  AxiomTab.workspace: AxiomGlyph.cube,
  AxiomTab.scan: AxiomGlyph.scan,
  AxiomTab.sessions: AxiomGlyph.sessions,
  AxiomTab.library: AxiomGlyph.library,
};

/// The compact mobile bar: Workspace, Scan, Sessions, Library.
///
/// Scan is the prominent central action and never reads as "selected" — it
/// opens the camera over the shell rather than swapping a tab body.
class AxiomBottomNav extends StatelessWidget {
  const AxiomBottomNav({
    super.key,
    required this.current,
    required this.onSelect,
  });

  final AxiomTab current;
  final ValueChanged<AxiomTab> onSelect;

  static const double height = 62;

  /// Every item reserves the same height for its mark, so the four labels
  /// share one baseline whatever shape sits above them.
  static const double markHeight = 40;

  /// The selected item's rule. Unselected items reserve the same space so
  /// nothing shifts when the selection moves.
  static const double indicator = 2;

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.line)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: height,
          child: Row(
            children: [
              for (final tab in AxiomTab.values)
                Expanded(
                  child: tab == AxiomTab.scan
                      ? _ScanItem(onPressed: () => onSelect(tab))
                      : _NavItem(
                          tab: tab,
                          selected: tab == current,
                          onPressed: () => onSelect(tab),
                        ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.tab,
    required this.selected,
    required this.onPressed,
  });

  final AxiomTab tab;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;

    return AxiomInteractive(
      onTap: onPressed,
      semanticLabel: tab.label,
      builder: (context, state) {
        final tint = selected
            ? c.accent
            : state.lit
            ? c.ink
            : c.inkMuted;
        return Semantics(
          selected: selected,
          child: _NavSlot(
            selected: selected,
            label: tab.label,
            tint: tint,
            mark: AxiomIcon(
              _tabGlyphs[tab]!,
              size: 21,
              color: tint,
              strokeWidth: selected ? 1.9 : 1.6,
            ),
          ),
        );
      },
    );
  }
}

class _ScanItem extends StatelessWidget {
  const _ScanItem({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;

    return AxiomInteractive(
      onTap: onPressed,
      semanticLabel: 'Scan object, opens the camera',
      builder: (context, state) {
        // Prominent without breaking the four-up rhythm: the only filled
        // mark in the bar, and the only one never shown as selected. It
        // uses the same slot as the others, so its label lines up with
        // theirs exactly.
        return _NavSlot(
          selected: false,
          label: 'Scan',
          tint: c.ink,
          bold: true,
          mark: AnimatedContainer(
            duration: AxiomMotion.feedback,
            curve: AxiomMotion.standard,
            width: AxiomBottomNav.markHeight,
            height: AxiomBottomNav.markHeight,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: state.pressed ? c.accent : c.ink,
              shape: BoxShape.circle,
              border: Border.all(
                color: state.focused ? c.accent : const Color(0x00000000),
                width: 2,
              ),
            ),
            child: AxiomIcon(
              AxiomGlyph.scan,
              size: 20,
              color: c.surface,
              strokeWidth: 1.8,
            ),
          ),
        );
      },
    );
  }
}

/// One item of the bar: a fixed-height mark, one gap, one label.
///
/// Every item is built from this, which is what keeps the four labels on a
/// single baseline no matter how tall the mark above them is.
class _NavSlot extends StatelessWidget {
  const _NavSlot({
    required this.selected,
    required this.label,
    required this.tint,
    required this.mark,
    this.bold = false,
  });

  final bool selected;
  final String label;
  final Color tint;
  final Widget mark;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    final t = context.ax.text;

    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: selected ? c.accent : const Color(0x00000000),
            width: AxiomBottomNav.indicator,
          ),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: AxiomBottomNav.markHeight,
            child: Center(child: mark),
          ),
          const SizedBox(height: AxiomSpace.xs),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: t.label.copyWith(
              color: tint,
              fontWeight: selected || bold ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

/// The expanded-width alternative: a rail on the leading edge.
class AxiomNavRail extends StatelessWidget {
  const AxiomNavRail({
    super.key,
    required this.current,
    required this.onSelect,
  });

  final AxiomTab current;
  final ValueChanged<AxiomTab> onSelect;

  static const double width = 92;

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    return Container(
      width: width,
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(right: BorderSide(color: c.line)),
      ),
      child: SafeArea(
        right: false,
        child: Column(
          children: [
            const SizedBox(height: AxiomSpace.xl),
            for (final tab in AxiomTab.values)
              Padding(
                padding: const EdgeInsets.only(bottom: AxiomSpace.sm),
                child: SizedBox(
                  height: 64,
                  child: tab == AxiomTab.scan
                      ? _ScanItem(onPressed: () => onSelect(tab))
                      : _NavItem(
                          tab: tab,
                          selected: tab == current,
                          onPressed: () => onSelect(tab),
                        ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
