import 'package:flutter/widgets.dart';

import '../app/tokens.dart';
import '../shared/widgets/axiom_scaffold.dart';

/// Stands in for a route that later checkpoints will build.
///
/// It exists so that nothing in the interface leads nowhere: the route renders,
/// says plainly what is not built yet, and gives a way back. It is never shown
/// as a product feature, and no screen links to it as if it worked.
class NotReadyPage extends StatelessWidget {
  const NotReadyPage({
    super.key,
    required this.title,
    required this.explanation,
  });

  final String title;
  final String explanation;

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    final t = context.ax.text;

    return AxiomScaffold(
      topBar: AxiomTopBar(
        title: title,
        onBack: () => Navigator.of(context).maybePop(),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AxiomSpace.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('NOT BUILT YET', style: t.label.copyWith(color: c.caution)),
              const SizedBox(height: AxiomSpace.sm),
              Text(explanation, style: t.bodyMuted),
            ],
          ),
        ),
      ),
    );
  }
}
