import 'package:flutter/widgets.dart';

import '../../app/tokens.dart';
import '../../widgets/interactive.dart';
import 'axiom_icons.dart';

/// The one filled action a screen is allowed. Obsidian pill, ivory label —
/// the landing page's `Explore` button, sized for a thumb.
class PrimaryAction extends StatelessWidget {
  const PrimaryAction({
    super.key,
    required this.label,
    required this.onPressed,
    this.glyph = AxiomGlyph.forward,
    this.expand = false,
    this.semanticLabel,
  });

  final String label;

  /// Null disables the action; it stays visible and legible, so the reason can
  /// be explained next to it rather than by a missing button.
  final VoidCallback? onPressed;
  final AxiomGlyph? glyph;
  final bool expand;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    final t = context.ax.text;
    final enabled = onPressed != null;

    return AxiomInteractive(
      onTap: onPressed,
      semanticLabel: semanticLabel ?? label,
      builder: (context, state) {
        final background = enabled
            ? (state.pressed ? c.accent : c.ink)
            : c.inkFaint;
        return AnimatedContainer(
          duration: AxiomMotion.feedback,
          curve: AxiomMotion.standard,
          width: expand ? double.infinity : null,
          constraints: const BoxConstraints(minHeight: AxiomSpace.touch),
          padding: const EdgeInsets.symmetric(
            horizontal: AxiomSpace.xl,
            vertical: AxiomSpace.md,
          ),
          decoration: BoxDecoration(
            color: background,
            borderRadius: AxiomRadius.pill,
            border: Border.all(
              color: state.focused ? c.accent : const Color(0x00000000),
              width: 2,
            ),
          ),
          child: Row(
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: t.action.copyWith(color: c.surface),
                ),
              ),
              if (glyph != null) ...[
                const SizedBox(width: AxiomSpace.md),
                AxiomIcon(glyph!, size: 18, color: c.surface),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// An outlined action for the second choice on a screen.
class SecondaryAction extends StatelessWidget {
  const SecondaryAction({
    super.key,
    required this.label,
    required this.onPressed,
    this.glyph,
    this.expand = false,
    this.tone,
  });

  final String label;
  final VoidCallback? onPressed;
  final AxiomGlyph? glyph;
  final bool expand;

  /// Overrides the label and border colour — used for destructive choices.
  final Color? tone;

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    final t = context.ax.text;
    final enabled = onPressed != null;
    final ink = enabled ? (tone ?? c.ink) : c.inkFaint;

    return AxiomInteractive(
      onTap: onPressed,
      semanticLabel: label,
      builder: (context, state) {
        return AnimatedContainer(
          duration: AxiomMotion.feedback,
          curve: AxiomMotion.standard,
          width: expand ? double.infinity : null,
          constraints: const BoxConstraints(minHeight: AxiomSpace.touch),
          padding: const EdgeInsets.symmetric(
            horizontal: AxiomSpace.xl,
            vertical: AxiomSpace.md,
          ),
          decoration: BoxDecoration(
            color: state.pressed ? c.accentSurface : null,
            borderRadius: AxiomRadius.pill,
            border: Border.all(
              color: state.focused || state.hovered ? c.accent : c.line,
              width: state.focused ? 2 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (glyph != null) ...[
                AxiomIcon(glyph!, size: 18, color: ink),
                const SizedBox(width: AxiomSpace.md),
              ],
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: t.action.copyWith(color: ink),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// A square 48 dp control. The glyph may be smaller; the target never is.
class IconControl extends StatelessWidget {
  const IconControl({
    super.key,
    required this.glyph,
    required this.onPressed,
    required this.semanticLabel,
    this.size = 22,
    this.color,
    this.onDark = false,
  });

  final AxiomGlyph glyph;
  final VoidCallback? onPressed;
  final String semanticLabel;
  final double size;
  final Color? color;

  /// On camera and viewer surfaces the control sits on a scrim instead of ink.
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    final enabled = onPressed != null;
    final ink =
        color ??
        (onDark
            ? AxiomPalette.ivory
            : enabled
            ? c.ink
            : c.inkFaint);

    return AxiomInteractive(
      onTap: onPressed,
      semanticLabel: semanticLabel,
      builder: (context, state) {
        return AnimatedContainer(
          duration: AxiomMotion.feedback,
          curve: AxiomMotion.standard,
          width: AxiomSpace.touch,
          height: AxiomSpace.touch,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: onDark
                ? const Color(0x4D000000)
                : state.pressed
                ? c.accentSurface
                : null,
            border: Border.all(
              color: state.focused ? c.accent : const Color(0x00000000),
              width: 2,
            ),
          ),
          child: AxiomIcon(glyph, size: size, color: ink),
        );
      },
    );
  }
}

/// A text-only action, used inside headers and rows.
class TextAction extends StatelessWidget {
  const TextAction({
    super.key,
    required this.label,
    required this.onPressed,
    this.tone,
    this.flushEnd = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color? tone;

  /// Drops the padding on the trailing side so the label itself ends on
  /// the gutter. Used where this sits at the end of a row.
  final bool flushEnd;

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    final t = context.ax.text;
    final ink = onPressed == null ? c.inkFaint : (tone ?? c.accent);

    return AxiomInteractive(
      onTap: onPressed,
      semanticLabel: label,
      builder: (context, state) {
        return Container(
          constraints: const BoxConstraints(minHeight: AxiomSpace.touch),
          alignment: Alignment.center,
          padding: EdgeInsets.only(
            left: AxiomSpace.md,
            right: flushEnd ? 0 : AxiomSpace.md,
          ),
          decoration: BoxDecoration(
            borderRadius: AxiomRadius.card,
            border: Border.all(
              color: state.focused ? c.accent : const Color(0x00000000),
              width: 2,
            ),
          ),
          child: Text(
            label,
            style: t.action.copyWith(
              color: ink,
              decoration: state.hovered
                  ? TextDecoration.underline
                  : TextDecoration.none,
              decorationColor: ink,
            ),
          ),
        );
      },
    );
  }
}
