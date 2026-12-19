import 'package:flutter/widgets.dart';

import '../features/home/home_page.dart';
import '../features/library/library_page.dart';
import '../features/sessions/sessions_page.dart';
import '../shared/widgets/axiom_bottom_nav.dart';
import 'routes.dart';
import 'tokens.dart';

/// Holds the three browsing destinations and the navigation chrome.
///
/// Scan is not a body: selecting it pushes the immersive camera route over the
/// shell, so the shell's state survives the capture and the user comes back to
/// exactly where they were. The bar is hidden automatically on every pushed
/// route, because those routes cover it.
class AppShell extends StatefulWidget {
  const AppShell({super.key, this.initialTab = AxiomTab.workspace});

  final AxiomTab initialTab;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late AxiomTab _tab = widget.initialTab;

  static const List<AxiomTab> _bodies = [
    AxiomTab.workspace,
    AxiomTab.sessions,
    AxiomTab.library,
  ];

  void _select(AxiomTab tab) {
    if (tab == AxiomTab.scan) {
      Navigator.of(context).pushNamed(AxiomRoutes.scan);
      return;
    }
    if (tab == _tab) return;
    setState(() => _tab = tab);
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final expanded = width >= 840;

    final stack = IndexedStack(
      index: _bodies.indexOf(_tab).clamp(0, _bodies.length - 1),
      children: const [HomePage(), SessionsPage(), LibraryPage()],
    );

    final tokens = AxiomTokens.dark;

    return AxiomAppTheme(
      tokens: tokens,
      child: ColoredBox(
        color: tokens.colors.surface,
        child: expanded
            ? Row(
                children: [
                  AxiomNavRail(current: _tab, onSelect: _select),
                  Expanded(child: stack),
                ],
              )
            : Column(
                children: [
                  Expanded(child: stack),
                  AxiomBottomNav(current: _tab, onSelect: _select),
                ],
              ),
      ),
    );
  }
}
