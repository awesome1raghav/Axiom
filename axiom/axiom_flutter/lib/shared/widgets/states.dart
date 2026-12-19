import 'package:flutter/widgets.dart';

import '../../app/tokens.dart';
import 'actions.dart';
import 'axiom_icons.dart';

/// Nothing here yet, and what to do about it.
///
/// An empty state always names the reason and offers the one action that
/// resolves it. It never apologises and never shows a decorative
/// illustration in place of an explanation.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    required this.body,
    this.glyph = AxiomGlyph.cube,
    this.actionLabel,
    this.onAction,
    this.secondaryLabel,
    this.onSecondary,
  });

  final String title;
  final String body;
  final AxiomGlyph glyph;
  final String? actionLabel;
  final VoidCallback? onAction;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    final t = context.ax.text;

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: AxiomSpace.gutter(MediaQuery.sizeOf(context).width),
          vertical: AxiomSpace.xl,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AxiomIcon(glyph, size: 28, color: c.inkFaint, strokeWidth: 1.4),
              const SizedBox(height: AxiomSpace.lg),
              Text(title, style: t.titleLarge),
              const SizedBox(height: AxiomSpace.sm),
              Text(body, style: t.bodyMuted),
              if (actionLabel != null) ...[
                const SizedBox(height: AxiomSpace.xl),
                PrimaryAction(label: actionLabel!, onPressed: onAction),
              ],
              if (secondaryLabel != null) ...[
                const SizedBox(height: AxiomSpace.sm),
                TextAction(label: secondaryLabel!, onPressed: onSecondary),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Working, with a label that says what is being waited for.
class LoadingState extends StatefulWidget {
  const LoadingState({super.key, this.label = 'Loading', this.compact = false});

  final String label;
  final bool compact;

  @override
  State<LoadingState> createState() => _LoadingStateState();
}

class _LoadingStateState extends State<LoadingState>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // A reduced-motion setting stops the sweep; the label still says what is
    // happening, so nothing is lost by holding still.
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
      _controller.value = 0;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    final t = context.ax.text;

    final bar = SizedBox(
      width: 96,
      height: 2,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) =>
            CustomPaint(painter: _SweepPainter(_controller.value, c)),
      ),
    );

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        bar,
        const SizedBox(height: AxiomSpace.md),
        Semantics(liveRegion: true, child: Text(widget.label, style: t.label)),
      ],
    );

    if (widget.compact) return content;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AxiomSpace.xl),
        child: content,
      ),
    );
  }
}

class _SweepPainter extends CustomPainter {
  _SweepPainter(this.t, this.colors);

  final double t;
  final AxiomColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final track = Paint()..color = colors.lineSoft;
    canvas.drawRect(Offset.zero & size, track);

    final span = size.width * .38;
    // Travels the full width plus its own length, so it enters and leaves
    // cleanly rather than appearing to bounce.
    final x = (size.width + span) * t - span;
    final head = Paint()..color = colors.accent;
    canvas.drawRect(Rect.fromLTWH(x, 0, span, size.height), head);
  }

  @override
  bool shouldRepaint(_SweepPainter old) => old.t != t || old.colors != colors;
}

enum BannerTone { neutral, caution, danger, accent }

/// A statement about the state of things: what is unavailable, what is a
/// sample, what has not been confirmed.
///
/// It sits in the layout rather than floating over it, because the facts it
/// carries are part of the page, not a notification to dismiss.
class StatusBanner extends StatelessWidget {
  const StatusBanner({
    super.key,
    required this.message,
    this.title,
    this.tone = BannerTone.neutral,
    this.glyph,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final String? title;
  final BannerTone tone;
  final AxiomGlyph? glyph;
  final String? actionLabel;
  final VoidCallback? onAction;

  Color _tint(AxiomColors c) => switch (tone) {
    BannerTone.neutral => c.inkMuted,
    BannerTone.caution => c.caution,
    BannerTone.danger => c.danger,
    BannerTone.accent => c.accent,
  };

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    final t = context.ax.text;
    final tint = _tint(c);

    return Semantics(
      liveRegion: tone != BannerTone.neutral,
      child: Container(
        padding: const EdgeInsets.all(AxiomSpace.md),
        decoration: BoxDecoration(
          color: c.surfaceRaised,
          borderRadius: AxiomRadius.card,
          border: Border.all(color: c.lineSoft),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(width: 2, height: 34, color: tint),
            const SizedBox(width: AxiomSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (title != null) ...[
                    Text(title!, style: t.label.copyWith(color: tint)),
                    const SizedBox(height: AxiomSpace.xs),
                  ],
                  Text(message, style: t.bodySmall.copyWith(color: c.ink)),
                  if (actionLabel != null) ...[
                    const SizedBox(height: AxiomSpace.xs),
                    TextAction(label: actionLabel!, onPressed: onAction),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Something went wrong, said plainly, with a way to try again.
class InlineError extends StatelessWidget {
  const InlineError({
    super.key,
    required this.message,
    this.title = 'Could not load this',
    this.onRetry,
    this.retryLabel = 'Try again',
  });

  final String message;
  final String title;
  final VoidCallback? onRetry;
  final String retryLabel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AxiomSpace.lg),
      child: StatusBanner(
        title: title,
        message: message,
        tone: BannerTone.danger,
        actionLabel: onRetry == null ? null : retryLabel,
        onAction: onRetry,
      ),
    );
  }
}
