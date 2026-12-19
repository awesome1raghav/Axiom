import 'package:flutter/widgets.dart';

/// Reserves the art lane and, when WebGL is unavailable, stands the matching
/// still in it. With the renderer live the slot collapses: the object is drawn
/// on the stage behind the page, framed into this same region.
class SculptureSlot extends StatelessWidget {
  const SculptureSlot({
    super.key,
    required this.pose,
    required this.live,
    required this.compact,
    this.minHeight = 0,
    this.height,
  });

  /// composed · open · unify · reason · govern · resolved
  final String pose;
  final bool live;
  final bool compact;
  final double minHeight;
  final double? height;

  @override
  Widget build(BuildContext context) {
    if (live) return const SizedBox.shrink();
    final file =
        'assets/img/continuum-$pose-${compact ? 'compact' : 'wide'}.webp';
    return SizedBox(
      height: height,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: minHeight),
        child: Image.asset(
          file,
          fit: BoxFit.contain,
          excludeFromSemantics: true,
          errorBuilder: (context, error, stack) => const SizedBox.expand(),
        ),
      ),
    );
  }
}
