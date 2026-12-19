import 'package:flutter/widgets.dart';

import '../../app/tokens.dart';
import 'actions.dart';
import 'axiom_icons.dart';

/// The page frame every AXIOM screen sits in.
///
/// It owns the surface colour, the safe areas and the slot order, so no screen
/// has to reinvent its chrome. Immersive routes pass `immersive: true` to get
/// the obsidian surface, no bottom bar, and content that runs under the status
/// bar.
class AxiomScaffold extends StatelessWidget {
  const AxiomScaffold({
    super.key,
    required this.body,
    this.topBar,
    this.bottomBar,
    this.immersive = false,
    this.surface,
    this.resizeToAvoidKeyboard = true,
  });

  final Widget body;
  final PreferredSizeWidget? topBar;
  final Widget? bottomBar;
  final bool immersive;
  final Color? surface;
  final bool resizeToAvoidKeyboard;

  @override
  Widget build(BuildContext context) {
    final tokens = immersive ? AxiomTokens.dark : context.ax;
    final background =
        surface ??
        (immersive ? tokens.colors.surfaceSunken : tokens.colors.surface);
    final media = MediaQuery.of(context);
    final keyboard = resizeToAvoidKeyboard ? media.viewInsets.bottom : 0.0;

    Widget content = Column(
      children: [
        ?topBar,
        Expanded(child: body),
        ?bottomBar,
      ],
    );

    if (!immersive) {
      content = SafeArea(top: topBar != null, bottom: true, child: content);
    } else {
      content = SafeArea(top: false, bottom: false, child: content);
    }

    return AxiomAppTheme(
      tokens: tokens,
      child: ColoredBox(
        color: background,
        child: Padding(
          padding: EdgeInsets.only(bottom: keyboard),
          child: content,
        ),
      ),
    );
  }
}

/// The header: an optional eyebrow, a title, a back control and trailing
/// actions. One hairline separates it from the content; nothing floats.
class AxiomTopBar extends StatelessWidget implements PreferredSizeWidget {
  const AxiomTopBar({
    super.key,
    this.title,
    this.eyebrow,
    this.onBack,
    this.actions = const [],
    this.leading,
    this.showDivider = true,
  });

  final String? title;
  final String? eyebrow;
  final VoidCallback? onBack;
  final List<Widget> actions;
  final Widget? leading;
  final bool showDivider;

  static const double height = 60;

  /// With an eyebrow the bar is taller, so the status line above the title
  /// can wrap instead of being cut off on a narrow screen.
  static const double heightWithEyebrow = 78;

  /// How far a glyph sits inside its own touch target. Shifting the bar's
  /// edge padding by this much puts the glyph itself on the body's gutter,
  /// which is what the eye actually lines up.
  static const double _glyphInset = (AxiomSpace.touch - 22) / 2;

  @override
  Size get preferredSize =>
      Size.fromHeight(eyebrow == null ? height : heightWithEyebrow);

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    final t = context.ax.text;

    final gutter = AxiomSpace.gutter(MediaQuery.sizeOf(context).width);
    final edge = (gutter - _glyphInset).clamp(0.0, gutter);

    return Container(
      height: preferredSize.height,
      padding: EdgeInsets.symmetric(horizontal: edge),
      decoration: BoxDecoration(
        border: showDivider
            ? Border(bottom: BorderSide(color: c.lineSoft))
            : null,
      ),
      child: Row(
        children: [
          if (onBack != null)
            IconControl(
              glyph: AxiomGlyph.back,
              onPressed: onBack,
              semanticLabel: 'Back',
            )
          else if (leading != null)
            leading!
          else
            const SizedBox.shrink(),
          Expanded(
            child: Padding(
              // Puts the title on the same gutter as the body beneath it,
              // whether or not a back control precedes it.
              padding: EdgeInsets.only(
                left: gutter - edge,
                right: _glyphInset,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (eyebrow != null)
                    Text(
                      eyebrow!.toUpperCase(),
                      style: t.label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  if (title != null)
                    Semantics(
                      header: true,
                      child: Text(
                        title!,
                        style: t.titleLarge,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
              ),
            ),
          ),
          ...actions,
        ],
      ),
    );
  }
}

/// A full-bleed hairline, used between rows and sections.
class AxiomDivider extends StatelessWidget {
  const AxiomDivider({super.key, this.inset = 0, this.strong = false});

  final double inset;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    return Padding(
      padding: EdgeInsets.only(left: inset),
      child: Container(height: 1, color: strong ? c.line : c.lineSoft),
    );
  }
}
