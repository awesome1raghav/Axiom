import 'package:flutter/widgets.dart';

import 'metrics.dart';
import 'palette.dart';
import 'typography.dart';

export 'metrics.dart';
export 'palette.dart';
export 'typography.dart';

/// One place the whole interface reads its palette, scale and type from.
class AxiomTheme extends InheritedWidget {
  AxiomTheme({
    super.key,
    required this.palette,
    required this.metrics,
    required super.child,
  }) : type = AxiomType(metrics, palette);

  final AxiomPalette palette;
  final AxiomMetrics metrics;
  final AxiomType type;

  static AxiomTheme of(BuildContext context) {
    final theme = context.dependOnInheritedWidgetOfExactType<AxiomTheme>();
    assert(theme != null, 'No AxiomTheme in the widget tree.');
    return theme!;
  }

  @override
  bool updateShouldNotify(AxiomTheme old) =>
      old.palette != palette || old.metrics != metrics;
}

extension AxiomThemeAccess on BuildContext {
  AxiomPalette get colors => AxiomTheme.of(this).palette;
  AxiomMetrics get metrics => AxiomTheme.of(this).metrics;
  AxiomType get type => AxiomTheme.of(this).type;
}
