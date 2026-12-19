import 'package:axiom/app/axiom_app.dart';
import 'package:axiom/app/routes.dart';
import 'package:axiom/services/access_service.dart';
import 'package:axiom/shared/widgets/actions.dart';
import 'package:axiom/shared/widgets/axiom_bottom_nav.dart';
import 'package:axiom_client/axiom_client.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('route table', () {
    test('an empty or root path opens Home', () {
      expect(AxiomRouteMatch.parse(null).kind, AxiomRouteKind.home);
      expect(AxiomRouteMatch.parse('/').kind, AxiomRouteKind.home);
      expect(AxiomRouteMatch.parse('/home').kind, AxiomRouteKind.home);
      expect(
        AxiomRouteMatch.parse('/workspace').kind,
        AxiomRouteKind.workspace,
      );
    });

    test('session sub-routes keep their id', () {
      final guide = AxiomRouteMatch.parse(AxiomRoutes.sessionGuide('s-7'));
      expect(guide.kind, AxiomRouteKind.sessionGuide);
      expect(guide.id, 's-7');

      final share = AxiomRouteMatch.parse('/sessions/s-7/share');
      expect(share.kind, AxiomRouteKind.sessionShare);
      expect(share.id, 's-7');
    });

    test('a guide is not mistaken for a reference', () {
      expect(
        AxiomRouteMatch.parse('/library/guides/g1').kind,
        AxiomRouteKind.guide,
      );
      expect(
        AxiomRouteMatch.parse('/library/ref-1').kind,
        AxiomRouteKind.reference,
      );
    });

    test('an unknown path resolves to unknown, never to Home', () {
      expect(AxiomRouteMatch.parse('/nope').kind, AxiomRouteKind.unknown);
      expect(
        AxiomRouteMatch.parse('/sessions/s-7/teleport').kind,
        AxiomRouteKind.unknown,
      );
    });

    test('every route reports the tab it belongs under', () {
      expect(AxiomRouteMatch.parse('/library/ref-1').tab, AxiomTab.library);
      expect(AxiomRouteMatch.parse('/sessions/s-7').tab, AxiomTab.sessions);
      expect(AxiomRouteMatch.parse('/settings').tab, AxiomTab.workspace);
    });

    test('query strings do not change the destination', () {
      expect(
        AxiomRouteMatch.parse('/sessions/s-7?view=3d').kind,
        AxiomRouteKind.session,
      );
    });
  });

  group('shell', () {
    Future<void> pumpApp(WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            accessServiceProvider.overrideWithValue(_TestAccessService()),
          ],
          child: const AxiomApp(),
        ),
      );
      await tester.pumpAndSettle();
    }

    Finder inNav(String label) => find.descendant(
      of: find.byType(AxiomBottomNav),
      matching: find.text(label),
    );

    testWidgets('opens the workspace with all four destinations', (
      tester,
    ) async {
      await pumpApp(tester);
      expect(find.byType(AxiomBottomNav), findsOneWidget);
      for (final tab in AxiomTab.values) {
        expect(inNav(tab.label), findsOneWidget, reason: tab.label);
      }
    });

    testWidgets('every destination carries a semantics label', (tester) async {
      await pumpApp(tester);
      final semantics = tester.ensureSemantics();
      expect(
        tester.getSemantics(inNav('Sessions')).label,
        contains('Sessions'),
      );
      expect(
        tester.getSemantics(inNav('Scan')).label,
        contains('opens the camera'),
      );
      semantics.dispose();
    });

    testWidgets(
      'Home opens the compact landing page and Try AXIOM returns to the workspace',
      (tester) async {
        await tester.runAsync(() async {
          for (final (family, weights) in [
            ('Archivo', [500, 600, 800]),
            ('Inter', [400, 500]),
          ]) {
            final fonts = FontLoader(family);
            for (final weight in weights) {
              fonts.addFont(
                rootBundle.load('assets/fonts/$family-$weight.ttf'),
              );
            }
            await fonts.load();
          }
        });
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(disableAnimations: true);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        await pumpApp(tester);
        await tester.tap(
          find.byWidgetPredicate(
            (widget) => widget is IconControl && widget.semanticLabel == 'Home',
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(AxiomBottomNav), findsNothing);
        await tester.tap(find.text('Try AXIOM'));
        await tester.pumpAndSettle();
        expect(inNav('Workspace'), findsOneWidget);
      },
    );

    testWidgets('selecting Sessions swaps the body, not the bar', (
      tester,
    ) async {
      await pumpApp(tester);
      await tester.tap(inNav('Sessions'));
      await tester.pumpAndSettle();
      expect(find.byType(AxiomBottomNav), findsOneWidget);
      // The nav label plus the body heading.
      expect(find.text('Sessions'), findsNWidgets(2));
    });

    testWidgets('Scan opens over the shell and can be dismissed', (
      tester,
    ) async {
      await pumpApp(tester);
      await tester.tap(inNav('Scan'));
      await tester.pumpAndSettle();
      // No camera adapter in this build, so the screen says so instead of
      // showing a preview.
      expect(find.text('No camera here'), findsOneWidget);
      expect(find.byType(AxiomBottomNav), findsNothing);

      await tester.tap(find.byType(IconControl).first);
      await tester.pumpAndSettle();
      expect(find.byType(AxiomBottomNav), findsOneWidget);
    });

    testWidgets('an unknown route still renders a way back', (tester) async {
      await pumpApp(tester);
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      navigator.pushNamed('/library/guides');
      await tester.pumpAndSettle();
      expect(find.text('Page not found'), findsOneWidget);
      await tester.tap(find.byType(IconControl).first);
      await tester.pumpAndSettle();
      expect(find.byType(AxiomBottomNav), findsOneWidget);
    });
  });
}

class _TestAccessService extends AccessService {
  _TestAccessService() : super(Client('http://localhost/').access);

  @override
  Future<bool> status() async => false;
}
