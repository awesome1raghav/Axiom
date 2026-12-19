import 'package:flutter/widgets.dart';

import '../core/theme.dart';

/// `.wrap`: the centred content column — full width up to 1680, with the
/// responsive page padding on both sides.
class AxiomWrap extends StatelessWidget {
  const AxiomWrap({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final m = context.metrics;
    return Align(
      alignment: Alignment.center,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1680),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: m.pad),
          child: child,
        ),
      ),
    );
  }
}

/// A hairline rule in the page's own line colour.
class Hairline extends StatelessWidget {
  const Hairline({super.key, required this.color, this.height = 1, this.width});

  final Color color;
  final double height;
  final double? width;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    width: width,
    child: ColoredBox(color: color),
  );
}
