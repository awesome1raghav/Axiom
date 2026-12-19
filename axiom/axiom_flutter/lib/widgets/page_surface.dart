import 'package:flutter/widgets.dart';

import '../core/theme.dart';

/// The page itself: porcelain ivory under a soft studio highlight, crossing to
/// obsidian on the way into Contact. Painted in Dart, beneath the sculpture,
/// so the stage layer stays transparent and the UI always reads above it.
class PageSurface extends StatelessWidget {
  const PageSurface({super.key, required this.dark});

  /// 0 = daylight, 1 = the dark room. Driven by scroll.
  final double dark;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Stack(
        fit: StackFit.expand,
        children: [
          const ColoredBox(color: AxiomPalette.ivory),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(.48, -.28),
                radius: 1.05,
                colors: [Color(0x99FFFFFF), Color(0x00FFFFFF)],
                stops: [0, .7],
              ),
            ),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(-.4, 1.2),
                radius: 1.45,
                colors: [Color(0x0A101010), Color(0x00101010)],
                stops: [0, .6],
              ),
            ),
          ),
          if (dark > .001)
            Opacity(
              opacity: dark.clamp(0, 1),
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(0, -.28),
                    radius: 1.0,
                    colors: [
                      Color(0xFF1A1A1A),
                      Color(0xFF0B0B0B),
                      Color(0xFF070707),
                    ],
                    stops: [0, .62, 1],
                  ),
                ),
              ),
            ),
          // Material grain, as in the original stage.
          const Opacity(
            opacity: .055,
            child: Image(
              image: AssetImage('assets/img/grain.png'),
              repeat: ImageRepeat.repeat,
              fit: BoxFit.none,
              alignment: Alignment.topLeft,
              filterQuality: FilterQuality.none,
            ),
          ),
        ],
      ),
    );
  }
}
