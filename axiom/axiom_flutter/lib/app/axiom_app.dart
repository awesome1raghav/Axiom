import 'package:flutter/foundation.dart';
// Serverpod's sign-in UI uses Flutter Material.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'routes.dart';
import 'router.dart';
import 'tokens.dart';

/// The application root.
///
/// `MaterialApp` stays because Serverpod's sign-in UI is built on Material;
/// AXIOM's own screens are plain `widgets.dart` and read their design from
/// [AxiomAppTheme], which is installed above the navigator so every route —
/// including dialogs and sheets — can reach it.
class AxiomApp extends StatelessWidget {
  const AxiomApp({super.key});

  @override
  Widget build(BuildContext context) {
    const tokens = AxiomTokens.dark;
    final c = tokens.colors;

    return MaterialApp(
      title: 'AXIOM | Spatial inspection preview',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: c.accent,
          brightness: Brightness.dark,
          surface: c.surface,
        ),
        scaffoldBackgroundColor: c.surface,
        fontFamily: AxiomTextStyles.ui,
        splashFactory: NoSplash.splashFactory,
      ),
      initialRoute: kIsWeb ? '/' : AxiomRoutes.workspace,
      onGenerateInitialRoutes: (path) {
        final match = AxiomRouteMatch.parse(path);
        final isEntry =
            match.kind == AxiomRouteKind.home ||
            match.kind == AxiomRouteKind.workspace;
        return [
          if (!isEntry)
            AxiomRouter.onGenerateRoute(
              RouteSettings(name: kIsWeb ? '/' : AxiomRoutes.workspace),
            ),
          AxiomRouter.onGenerateRoute(RouteSettings(name: path)),
        ];
      },
      onGenerateRoute: AxiomRouter.onGenerateRoute,
      builder: (context, child) {
        return AxiomAppTheme(
          tokens: tokens,
          child: Material(
            type: MaterialType.transparency,
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
    );
  }
}
