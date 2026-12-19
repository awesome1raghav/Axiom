// ignore: deprecated_member_use
import 'package:flutter/widgets.dart';

import '../../app/tokens.dart';
import '../../core/live/guidance.dart';
import '../../core/live/tracker.dart';

/// Draws the live marks over the camera preview: a bracket where each code
/// actually is, and a label pinned to it on both axes.
///
/// Positions come only from the detector. A reading with no position, or
/// one whose code lies outside the visible crop, is not drawn here: a label
/// floating over the wrong part of the picture would be a claim about the
/// object that nothing supports. Those are listed in the panel instead.
class GuidanceOverlay extends StatelessWidget {
  const GuidanceOverlay({
    super.key,
    required this.tracks,
    required this.imageSize,
    this.mirrored = false,
  });

  final List<Track> tracks;

  /// The frame the detector measured against. The preview uses
  /// BoxFit.cover, and [projectToView] applies the same crop.
  final Size imageSize;

  /// True when the preview is drawn mirrored but the detector's corners are
  /// not (a front camera on a phone).
  final bool mirrored;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final view = Size(box.maxWidth, box.maxHeight);
        final rects = <int, Rect>{};
        for (final track in tracks) {
          final bounds = track.bounds;
          if (bounds == null) continue;
          final rect = projectToView(
            bounds,
            imageSize,
            view,
            mirrored: mirrored,
          );
          if (rect != null) rects[track.id] = rect;
        }

        final visible = tracks.where((t) => rects.containsKey(t.id));
        return IgnorePointer(
          child: CustomMultiChildLayout(
            delegate: _MarkLayout(rects),
            children: [
              for (final track in visible) ...[
                LayoutId(
                  id: 'b${track.id}',
                  child: CustomPaint(
                    painter: _BracketPainter(_tone(track.mark.tone)),
                  ),
                ),
                LayoutId(
                  id: 'l${track.id}',
                  child: MarkLabel(
                    key: ValueKey('mark-label-${track.id}'),
                    mark: track.mark,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// Sizes each label to its content, then places it with [placeLabel] so it
/// follows its code horizontally and vertically and never leaves the view.
class _MarkLayout extends MultiChildLayoutDelegate {
  _MarkLayout(this.rects);

  final Map<int, Rect> rects;

  @override
  void performLayout(Size size) {
    final labelWidth = (size.width - 16).clamp(0.0, 300.0);
    rects.forEach((id, rect) {
      layoutChild('b$id', BoxConstraints.tight(rect.size));
      positionChild('b$id', rect.topLeft);

      final label = layoutChild(
        'l$id',
        BoxConstraints(maxWidth: labelWidth, minWidth: labelWidth),
      );
      positionChild('l$id', placeLabel(target: rect, label: label, view: size));
    });
  }

  @override
  bool shouldRelayout(_MarkLayout old) => true;
}

Color _tone(MarkTone tone) => switch (tone) {
  MarkTone.alert => const Color(0xFFE2574C),
  MarkTone.caution => const Color(0xFFD9A441),
  MarkTone.confirmed => const Color(0xFF5BA37F),
  MarkTone.neutral => const Color(0xFFAAB2BC),
};

/// The label itself: what was read, and where the reading came from.
class MarkLabel extends StatelessWidget {
  const MarkLabel({super.key, required this.mark, this.compact = false});

  final GuidanceMark mark;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final t = AxiomTokens.dark.text;
    final tint = _tone(mark.tone);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AxiomSpace.md,
        vertical: AxiomSpace.sm,
      ),
      decoration: BoxDecoration(
        color: const Color(0xF21A1C20),
        borderRadius: AxiomRadius.card,
        border: Border.all(color: tint, width: 1.5),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: tint, shape: BoxShape.circle),
              ),
              const SizedBox(width: AxiomSpace.sm),
              Expanded(
                child: Text(
                  mark.headline,
                  style: t.titleMedium.copyWith(color: tint),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            mark.detail,
            style: t.bodySmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (!compact) ...[
            const SizedBox(height: 2),
            Text(
              mark.basis,
              style: t.label.copyWith(letterSpacing: 0.2),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}

/// Corner brackets, not a filled box: the detector found a code, and the
/// bracket says where, without covering the thing being looked at.
class _BracketPainter extends CustomPainter {
  _BracketPainter(this.tint);

  final Color tint;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = tint
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    final arm = (size.shortestSide * .28).clamp(8.0, 28.0);
    final path = Path()
      ..moveTo(0, arm)
      ..lineTo(0, 0)
      ..lineTo(arm, 0)
      ..moveTo(size.width - arm, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, arm)
      ..moveTo(size.width, size.height - arm)
      ..lineTo(size.width, size.height)
      ..lineTo(size.width - arm, size.height)
      ..moveTo(arm, size.height)
      ..lineTo(0, size.height)
      ..lineTo(0, size.height - arm);
    canvas.drawPath(path, stroke);
  }

  @override
  bool shouldRepaint(_BracketPainter old) => old.tint != tint;
}
