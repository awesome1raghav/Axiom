import 'package:axiom/app/axiom_app.dart';
import 'package:axiom/core/domain/domain.dart';
import 'package:axiom/core/preview/preview_repositories.dart';
import 'package:axiom/core/providers.dart';
import 'package:axiom/shared/widgets/cards.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Pumps the real app, so these exercise the router and the shell too.
Future<NavigatorState> pumpApp(
  WidgetTester tester, {
  List<InspectionSession> sessions = const [],
  Size size = const Size(390, 844),
}) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        referenceRepositoryProvider.overrideWithValue(
          PreviewReferenceRepository(latency: Duration.zero),
        ),
        sessionRepositoryProvider.overrideWith((ref) {
          final repository = PreviewSessionRepository(seed: [...sessions]);
          ref.onDispose(repository.dispose);
          return repository;
        }),
      ],
      child: const AxiomApp(),
    ),
  );
  await tester.pumpAndSettle();
  return tester.state<NavigatorState>(find.byType(Navigator));
}

InspectionSession sessionFor(String id, {String? referenceId}) =>
    InspectionSession(
      id: id,
      title: referenceId == null ? 'Unidentified object' : 'Training rig',
      createdAt: DateTime.utc(2026, 2, 1),
      updatedAt: DateTime.utc(2026, 2, 1),
      saveState: SaveState.memoryOnly,
      referenceId: referenceId,
    );

void main() {
  group('Home', () {
    testWidgets('says what the build cannot do, without being asked', (
      tester,
    ) async {
      await pumpApp(tester);
      await tester.dragUntilVisible(
        find.text('Sample preview'),
        find.byType(ListView).first,
        const Offset(0, -120),
      );
      expect(find.text('Sample preview'), findsOneWidget);
      expect(
        find.textContaining(
          'This preview does not include live camera capture',
        ),
        findsOneWidget,
      );
    });

    testWidgets('with no sessions, explains how one starts', (tester) async {
      await pumpApp(tester);
      await tester.drag(find.byType(ListView).first, const Offset(0, -560));
      await tester.pumpAndSettle();
      expect(find.textContaining('Nothing in progress'), findsOneWidget);
      expect(find.byType(SessionCard), findsNothing);
    });

    testWidgets('shows recent sessions with the object they are of', (
      tester,
    ) async {
      await pumpApp(
        tester,
        sessions: [sessionFor('s1', referenceId: 'ref-ta1')],
      );
      await tester.drag(find.byType(ListView).first, const Offset(0, -560));
      await tester.pumpAndSettle();
      expect(find.byType(SessionCard), findsOneWidget);
      expect(find.text('Training Assembly TA-1 (sample)'), findsOneWidget);
      // The card states where the work lives rather than implying a save.
      expect(find.textContaining('This session only'), findsOneWidget);
    });

    testWidgets('reaches Settings', (tester) async {
      await pumpApp(tester);
      await tester.tap(find.bySemanticsLabel('Settings'));
      await tester.pumpAndSettle();
      await tester.dragUntilVisible(
        find.text('What this build can do'.toUpperCase()),
        find.byType(ListView),
        const Offset(0, -200),
      );
      expect(find.text('What this build can do'.toUpperCase()), findsOneWidget);
    });
  });

  group('Library', () {
    testWidgets('lists every reference, unopenable ones included', (
      tester,
    ) async {
      final navigator = await pumpApp(tester);
      navigator.pushNamed('/library');
      await tester.pumpAndSettle();

      expect(find.byType(ObjectSummary), findsNWidgets(3));
      expect(find.textContaining('REFERENCE UNAVAILABLE'), findsOneWidget);
    });

    testWidgets('search narrows the list and can be cleared', (tester) async {
      final navigator = await pumpApp(tester);
      navigator.pushNamed('/library');
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(EditableText), 'TA-2');
      await tester.pumpAndSettle();
      expect(find.byType(ObjectSummary), findsOneWidget);

      await tester.enterText(find.byType(EditableText), 'zzz');
      await tester.pumpAndSettle();
      expect(find.text('Nothing matches'), findsOneWidget);

      await tester.tap(find.text('Clear the search'));
      await tester.pumpAndSettle();
      expect(find.byType(ObjectSummary), findsNWidgets(3));
    });
  });

  group('Reference detail', () {
    testWidgets('a reference with no 3D asset says so and still opens', (
      tester,
    ) async {
      final navigator = await pumpApp(tester);
      navigator.pushNamed('/library/ref-ta1');
      await tester.pumpAndSettle();

      expect(find.text('3D model unavailable'), findsOneWidget);
      expect(find.byType(ComponentRow), findsNWidgets(5));
      expect(find.text('Open a session'), findsOneWidget);

      await tester.dragUntilVisible(
        find.textContaining('NOT REVIEWED BY ANYONE'),
        find.byType(ListView),
        const Offset(0, -200),
      );
      expect(find.textContaining('NOT REVIEWED BY ANYONE'), findsOneWidget);
    });

    testWidgets('a missing source is listed, not hidden', (tester) async {
      final navigator = await pumpApp(tester);
      navigator.pushNamed('/library/ref-ta2');
      await tester.pumpAndSettle();
      expect(find.text('Source unavailable'), findsWidgets);
    });

    testWidgets('an unopenable reference offers no session', (tester) async {
      final navigator = await pumpApp(tester);
      navigator.pushNamed('/library/ref-bb1');
      await tester.pumpAndSettle();

      expect(find.text('Open a session'), findsNothing);
      expect(
        find.textContaining('Opening a session is unavailable'),
        findsOneWidget,
      );
    });

    testWidgets('opening a session creates one and leaves the reference', (
      tester,
    ) async {
      final navigator = await pumpApp(tester);
      navigator.pushNamed('/library/ref-ta1');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open a session'));
      await tester.pumpAndSettle();

      // The workspace opens on the session that was really created.
      expect(find.text('Live'), findsOneWidget);
      expect(find.text('Evidence'), findsOneWidget);

      navigator.pop();
      navigator.pop();
      await tester.pumpAndSettle();
      navigator.pushNamed('/sessions');
      await tester.pumpAndSettle();
      expect(find.byType(SessionCard), findsOneWidget);
    });
  });

  group('Sessions', () {
    testWidgets('empty, it explains what a session is for', (tester) async {
      final navigator = await pumpApp(tester);
      navigator.pushNamed('/sessions');
      await tester.pumpAndSettle();
      expect(find.text('No sessions yet'), findsOneWidget);
    });

    testWidgets('lists what is there and warns that it is not saved', (
      tester,
    ) async {
      final navigator = await pumpApp(
        tester,
        sessions: [sessionFor('s1'), sessionFor('s2')],
      );
      navigator.pushNamed('/sessions');
      await tester.pumpAndSettle();
      expect(find.byType(SessionCard), findsNWidgets(2));
      expect(find.textContaining('held in memory'), findsOneWidget);
    });
  });

  group('Settings', () {
    testWidgets('inventories capabilities and never overstates one', (
      tester,
    ) async {
      final navigator = await pumpApp(tester);
      navigator.pushNamed('/settings');
      await tester.pumpAndSettle();

      // Near the top: the promise about where captures stay.
      expect(find.textContaining('Nothing leaves this device'), findsOneWidget);
      // The answer-service panel sits above the inventory now.
      expect(find.text('AI services'.toUpperCase()), findsOneWidget);
      await tester.dragUntilVisible(
        find.text('Camera'),
        find.byType(ListView),
        const Offset(0, -200),
      );
      expect(find.text('Camera'), findsOneWidget);
      expect(find.text('Object recognition'), findsOneWidget);
      // Nothing unbuilt is allowed to read as working.
      expect(
        find.text('NOT AVAILABLE IN THIS BUILD'),
        findsNWidgets(8),
        reason: 'eight capabilities have no implementation yet',
      );
      expect(find.text('SAMPLE DATA'), findsNWidgets(2));
      expect(find.text('AVAILABLE'), findsNothing);
    });

    testWidgets('a preference takes effect and is not claimed as saved', (
      tester,
    ) async {
      final navigator = await pumpApp(tester);
      navigator.pushNamed('/settings');
      await tester.pumpAndSettle();

      await tester.tap(find.text('Higher contrast'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Display preferences apply only to this run'),
        findsOneWidget,
      );
    });
  });

  group('layout', () {
    // An overflow throws in tests, so reaching the end of each of these is
    // the assertion.
    for (final size in const [Size(360, 640), Size(430, 932)]) {
      testWidgets('fits ${size.width.toInt()} px wide', (tester) async {
        final navigator = await pumpApp(
          tester,
          sessions: [sessionFor('s1', referenceId: 'ref-ta1')],
          size: size,
        );
        for (final route in ['/sessions', '/library', '/library/ref-ta1']) {
          navigator.pushNamed(route);
          await tester.pumpAndSettle();
          navigator.pop();
          await tester.pumpAndSettle();
        }
        navigator.pushNamed('/settings');
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  });
}
