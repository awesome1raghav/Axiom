import 'dart:io' show File;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/tokens.dart';
import '../../core/domain/domain.dart';
import '../../core/providers.dart';
import 'axiom_icons.dart';

/// Shows a capture, or says plainly that there is no photograph.
///
/// A sample capture has no image on purpose: nothing in this build is a
/// picture of a real object, and drawing a stand-in photograph would be the
/// first invented evidence in a product built around provenance.
class CapturePreview extends ConsumerWidget {
  const CapturePreview({
    super.key,
    required this.capture,
    this.aspectRatio = 3 / 4,
    this.onDark = true,
  });

  final CaptureRecord capture;
  final double aspectRatio;
  final bool onDark;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = onDark ? AxiomTokens.dark : AxiomTokens.light;
    final c = tokens.colors;
    final t = tokens.text;
    final photo = ref.watch(photoCacheProvider).read(capture.id);

    Widget surface;
    if (photo != null) {
      surface = Image.memory(
        photo,
        fit: BoxFit.contain,
        semanticLabel: 'Inspection photo',
      );
    } else if (capture.assetPath != null) {
      surface = Image.asset(capture.assetPath!, fit: BoxFit.cover);
    } else if (capture.localUri != null && !kIsWeb) {
      surface = Image.file(File(capture.localUri!), fit: BoxFit.cover);
    } else {
      surface = LayoutBuilder(
        builder: (context, box) {
          // A thumbnail cannot carry this wording legibly; scaled down it
          // reads as a smudge. There the glyph alone says it, and the
          // screen puts the words beside the frame instead.
          final roomForWords = box.maxWidth >= 200 && box.maxHeight >= 160;
          return Center(
            child: Padding(
              padding: EdgeInsets.all(
                roomForWords ? AxiomSpace.xl : AxiomSpace.md,
              ),
              // Scales down rather than overflowing when the frame is short.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AxiomIcon(
                      AxiomGlyph.camera,
                      size: 26,
                      color: c.inkFaint,
                      strokeWidth: 1.4,
                    ),
                    if (roomForWords) ...[
                      const SizedBox(height: AxiomSpace.md),
                      Text(
                        capture.isSample
                            ? 'No photograph'
                            : 'Photo unavailable',
                        style: t.titleMedium.copyWith(color: c.ink),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AxiomSpace.xs),
                      Text(
                        capture.note ??
                            (capture.isSample
                                ? 'This capture stands in for one. Nothing was photographed.'
                                : 'The capture record is saved. Photo files are available only during the app run that took them.'),
                        style: t.bodySmall.copyWith(color: c.inkMuted),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      );
    }

    return AspectRatio(
      aspectRatio: aspectRatio,
      child: Container(
        decoration: BoxDecoration(
          color: c.surfaceSunken,
          borderRadius: AxiomRadius.card,
          border: Border.all(color: c.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: LayoutBuilder(
          builder: (context, box) {
            // Below this the pill cannot hold its own text, and a clipped
            // half-word is worse than none. Where the preview is this
            // small it sits beside the same wording in plain text.
            final roomForPill = box.maxWidth >= 200;
            return Stack(
              fit: StackFit.expand,
              children: [
                surface,
                if (roomForPill)
                  Positioned(
                    left: AxiomSpace.md,
                    bottom: AxiomSpace.md,
                    right: AxiomSpace.md,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AxiomSpace.sm,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xB3101216),
                          borderRadius: AxiomRadius.pill,
                        ),
                        child: Text(
                          [
                            capture.origin.label.toUpperCase(),
                            capture.redactionState.label.toUpperCase(),
                          ].join(' · '),
                          style: AxiomTokens.dark.text.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// The framing guide drawn over a camera preview.
///
/// Four corner marks and nothing else: a box that tracked nothing would read
/// as recognition, and this build recognises nothing.
class CaptureFrame extends StatelessWidget {
  const CaptureFrame({super.key, this.label, this.preview});

  final String? label;
  final Widget? preview;

  @override
  Widget build(BuildContext context) {
    final t = AxiomTokens.dark.text;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: AspectRatio(
            aspectRatio: 1,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (preview != null) ClipRect(child: Center(child: preview)),
                const IgnorePointer(
                  child: CustomPaint(painter: _FramePainter()),
                ),
              ],
            ),
          ),
        ),
        if (label != null) ...[
          const SizedBox(height: AxiomSpace.lg),
          Text(label!, style: t.bodySmall, textAlign: TextAlign.center),
        ],
      ],
    );
  }
}

class _FramePainter extends CustomPainter {
  const _FramePainter();
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x99F2F0EB)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.square
      ..style = PaintingStyle.stroke;
    final arm = size.shortestSide * .12;

    void corner(Offset at, double dx, double dy) {
      canvas.drawLine(at, at.translate(arm * dx, 0), paint);
      canvas.drawLine(at, at.translate(0, arm * dy), paint);
    }

    corner(Offset.zero, 1, 1);
    corner(Offset(size.width, 0), -1, 1);
    corner(Offset(0, size.height), 1, -1);
    corner(Offset(size.width, size.height), -1, -1);
  }

  @override
  bool shouldRepaint(_FramePainter oldDelegate) => false;
}
