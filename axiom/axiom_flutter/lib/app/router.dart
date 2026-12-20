import '../features/shared/shared_evidence_page.dart';
import 'package:flutter/widgets.dart';

import '../features/library/reference_page.dart';
import '../features/not_ready_page.dart';
import '../features/scan/capture_review_page.dart';
import '../features/scan/match_review_page.dart';
import '../features/scan/live_guidance_page.dart';
import '../features/scan/scan_page.dart';
import '../features/workspace/share_page.dart';
import '../features/workspace/workspace_page.dart';
import '../features/pocket/pocket_screen.dart';
import '../features/settings/settings_page.dart';
import '../screens/home_screen.dart' as landing;
import 'app_shell.dart';
import 'routes.dart';
import 'tokens.dart';

/// Turns a path into a screen.
///
/// One router, one route table. Routes that later checkpoints will build get a
/// [NotReadyPage] rather than a blank page or a dead button, so every link in
/// the interface leads somewhere that can be navigated back out of.
abstract final class AxiomRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final match = AxiomRouteMatch.parse(settings.name);

    return switch (match.kind) {
      AxiomRouteKind.home => _page(settings, const landing.HomeScreen()),
      AxiomRouteKind.workspace => _page(settings, const AppShell()),
      AxiomRouteKind.sessions => _page(
        settings,
        const AppShell(initialTab: AxiomTab.sessions),
      ),
      AxiomRouteKind.library => _page(
        settings,
        const AppShell(initialTab: AxiomTab.library),
      ),
      AxiomRouteKind.settings => _page(settings, const SettingsPage()),
      AxiomRouteKind.pocket => _page(settings, const PocketScreen()),
      AxiomRouteKind.shared => _page(settings, const SharedEvidencePage()),

      AxiomRouteKind.scanLive => _page(
        settings,
        LiveGuidancePage(
          sessionId: settings.arguments is String
              ? settings.arguments as String
              : null,
        ),
        fullscreen: true,
      ),
      AxiomRouteKind.scan => _page(
        settings,
        ScanPage(
          sessionId: settings.arguments is String
              ? settings.arguments as String
              : null,
        ),
        fullscreen: true,
      ),
      AxiomRouteKind.scanReview => _page(
        settings,
        CaptureReviewPage(
          sessionId: settings.arguments is String
              ? settings.arguments as String
              : null,
        ),
      ),
      AxiomRouteKind.scanMatch => _page(settings, const MatchReviewPage()),

      AxiomRouteKind.session => _page(
        settings,
        match.id == null
            ? const NotReadyPage(
                title: 'Session',
                explanation: 'That address is missing a session id.',
              )
            : WorkspacePage(sessionId: match.id!),
      ),
      AxiomRouteKind.sessionGuide ||
      AxiomRouteKind.sessionDiagnosis ||
      AxiomRouteKind.sessionCompare ||
      AxiomRouteKind.sessionCircuit ||
      AxiomRouteKind.sessionMeasurement => _page(
        settings,
        const NotReadyPage(
          title: 'Object tools',
          explanation:
              'Guides, diagnosis, compare, circuit and measurement are P1 work, '
              'built after the P0 journey passes.',
        ),
      ),
      AxiomRouteKind.sessionShare => _page(
        settings,
        match.id == null
            ? const NotReadyPage(
                title: 'Share',
                explanation: 'That address is missing a session id.',
              )
            : SharePage(sessionId: match.id!),
      ),

      AxiomRouteKind.reference => _page(
        settings,
        match.id == null
            ? const NotReadyPage(
                title: 'Reference',
                explanation: 'That address is missing a reference id.',
              )
            : ReferencePage(referenceId: match.id!),
      ),
      AxiomRouteKind.guide => _page(
        settings,
        const NotReadyPage(
          title: 'Guide',
          explanation: 'Reading a guide is P1 work.',
        ),
      ),

      AxiomRouteKind.unknown => _page(
        settings,
        _UnknownRoute(path: match.path),
      ),
    };
  }

  static Route<dynamic> _page(
    RouteSettings settings,
    Widget child, {
    bool fullscreen = false,
  }) {
    return PageRouteBuilder<dynamic>(
      settings: settings,
      fullscreenDialog: fullscreen,
      transitionDuration: AxiomMotion.route,
      reverseTransitionDuration: AxiomMotion.state,
      pageBuilder: (context, animation, secondary) => child,
      transitionsBuilder: (context, animation, secondary, child) {
        // Respect the system setting: no sliding, just a cut.
        if (MediaQuery.disableAnimationsOf(context)) return child;
        final curved = CurvedAnimation(
          parent: animation,
          curve: AxiomMotion.standard,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, .02),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }
}

class _UnknownRoute extends StatelessWidget {
  const _UnknownRoute({required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    return NotReadyPage(
      title: 'Page not found',
      explanation:
          'Nothing in AXIOM answers to "$path". Go back and try again from '
          'Home.',
    );
  }
}

/// Re-exported so pages can push without importing the router.
void goTo(BuildContext context, String path) =>
    Navigator.of(context).pushNamed(path);
