import 'package:axiom/app/axiom_app.dart';
import 'package:axiom/core/preview/preview_repositories.dart';
import 'package:axiom/core/providers.dart';
import 'package:axiom/shared/widgets/cards.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Lets real work finish: the sample capture and the repositories hold a
/// short delay, which pumpAndSettle alone will not advance past.
Future<void> settle(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pumpAndSettle();
}

/// Scrolls until the target is genuinely on screen. A ListView builds a
/// little past its viewport, so a finder matching is not the same as the
/// widget being visible to a finger.
Future<void> scrollTo(WidgetTester tester, Finder target) async {
  final list = find.byType(ListView).first;
  final height = tester.view.physicalSize.height / tester.view.devicePixelRatio;
  // Clear of the top bar, and clear of the dock at the bottom.
  const safeTop = 8.0;
  final safeBottom = height - 8;

  for (var i = 0; i < 40; i++) {
    if (target.evaluate().isEmpty) {
      await tester.drag(list, const Offset(0, -140));
      await tester.pumpAndSettle();
      continue;
    }
    final box = tester.renderObject<RenderBox>(target.first);
    final listTop = tester
        .renderObject<RenderBox>(find.byType(ListView).first)
        .localToGlobal(Offset.zero)
        .dy;
    final top = box.localToGlobal(Offset.zero).dy - listTop;
    final bottom = top + box.size.height;
    if (top >= safeTop && bottom <= safeBottom) return;
    final delta = bottom > safeBottom
        ? -(bottom - safeBottom) - 8
        : safeTop - top + 8;
    await tester.drag(list, Offset(0, delta));
    await tester.pumpAndSettle();
  }
  throw StateError('Could not bring the target fully into view.');
}

Future<NavigatorState> pumpApp(
  WidgetTester tester, {
  Size size = const Size(390, 844),
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        referenceRepositoryProvider.overrideWithValue(
          PreviewReferenceRepository(latency: Duration.zero),
        ),
        sessionRepositoryProvider.overrideWith((ref) {
          final repository = PreviewSessionRepository(seed: []);
          ref.onDispose(repository.dispose);
          return repository;
        }),
      ],
      child: const AxiomApp(),
    ),
  );
  await settle(tester);
  return tester.state<NavigatorState>(find.byType(Navigator));
}

void main() {
  testWidgets('P0: scan, review, confirm a reference, ask, read the record', (
    tester,
  ) async {
    final navigator = await pumpApp(tester);

    // F02 — no camera adapter, so the screen offers what does work.
    navigator.pushNamed('/scan');
    await settle(tester);
    expect(find.text('No camera here'), findsOneWidget);
    expect(find.text('Continue with a sample capture'), findsOneWidget);

    await tester.tap(find.text('Continue with a sample capture'));
    await settle(tester);

    // F03 — the frame is held and labelled, and goes nowhere on its own.
    expect(find.text('Review capture'), findsOneWidget);
    expect(find.text('Sample image'), findsWidgets);
    expect(find.textContaining('No photograph'), findsOneWidget);

    await tester.tap(find.text('Use this capture'));
    await settle(tester);

    // F04 — nothing is recognised, and no confidence is shown.
    expect(find.text('Review the reference'), findsOneWidget);
    await scrollTo(tester, find.text('Training Assembly TA-1 (sample)'));
    await tester.tap(find.text('Training Assembly TA-1 (sample)'));
    await settle(tester);
    await tester.tap(find.text('Approve reference and continue'));
    await settle(tester);

    // F05 — the workspace, on the session that was actually created.
    expect(
      find.text('REFERENCE SELECTED · REVISION UNCONFIRMED'),
      findsOneWidget,
    );
    expect(find.text('Live'), findsOneWidget);

    // The capture came through to the live view.
    expect(find.textContaining('1 capture(s)'), findsOneWidget);

    // Ask: the question is kept, and the lack of an answer service is said.
    await tester.enterText(find.byType(EditableText), 'What is this?');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await settle(tester);

    // The answer opens in the Chat tab, as a conversation.
    expect(find.text('What is this?'), findsOneWidget);
    expect(
      find.textContaining('No answer service is connected'),
      findsOneWidget,
    );

    // The Evidence tab keeps the record, questions at the end of it.
    await tester.tap(find.text('Evidence'));
    await settle(tester);
    await scrollTo(tester, find.text('What is this?'));
    expect(find.text('What is this?'), findsOneWidget);
    await scrollTo(tester, find.text('NO ANSWER SERVICE CONNECTED'));
    expect(
      find.textContaining('No answer service is connected'),
      findsOneWidget,
    );

    // The record holds both pieces of evidence from the scan.
    expect(
      find.textContaining('You chose Training Assembly TA-1'),
      findsOneWidget,
    );
    expect(find.text('USER CONFIRMED'), findsWidgets);
  });

  testWidgets('a session can be finished without choosing a reference', (
    tester,
  ) async {
    final navigator = await pumpApp(tester);
    navigator.pushNamed('/scan');
    await settle(tester);
    await tester.tap(find.text('Continue with a sample capture'));
    await settle(tester);
    await tester.tap(find.text('Use this capture'));
    await settle(tester);
    await tester.tap(find.text('Continue without a reference'));
    await settle(tester);

    expect(find.text('NO REFERENCE · REVISION UNKNOWN'), findsOneWidget);

    // 3D has nothing to show, and says why rather than faking a viewer.
    await tester.tap(find.text('3D'));
    await settle(tester);
    expect(find.text('AI-generated approximation'), findsOneWidget);
  });

  testWidgets('share states exactly what cannot leave the device', (
    tester,
  ) async {
    final navigator = await pumpApp(tester);
    navigator.pushNamed('/scan');
    await settle(tester);
    await tester.tap(find.text('Continue with a sample capture'));
    await settle(tester);
    await tester.tap(find.text('Use this capture'));
    await settle(tester);
    await tester.tap(find.text('Continue without a reference'));
    await settle(tester);

    await tester.tap(find.bySemanticsLabel('Tools'));
    await settle(tester);
    await tester.tap(find.text('Share'));
    await settle(tester);

    expect(find.text('Nothing is shared'), findsOneWidget);
    expect(find.text('Only you'), findsOneWidget);
    expect(find.text('On this device only'), findsOneWidget);

    // The one thing that does work.
    await scrollTo(tester, find.text('Copy a written summary'));
    expect(find.text('Copy a written summary'), findsOneWidget);
  });

  testWidgets('the session reaches the sessions list and survives a swipe', (
    tester,
  ) async {
    final navigator = await pumpApp(tester);
    navigator.pushNamed('/scan');
    await settle(tester);
    await tester.tap(find.text('Continue with a sample capture'));
    await settle(tester);
    await tester.tap(find.text('Use this capture'));
    await settle(tester);
    await tester.tap(find.text('Continue without a reference'));
    await settle(tester);

    navigator.pushNamed('/sessions');
    await settle(tester);
    expect(find.byType(SessionCard), findsOneWidget);

    await tester.drag(find.byType(SessionCard), const Offset(-400, 0));
    await settle(tester);
    expect(find.text('Delete this session?'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await settle(tester);
    expect(find.byType(SessionCard), findsOneWidget);
  });

  // A RenderFlex overflow throws in a test, so walking the journey at each
  // width is a real layout assertion rather than a look at a screenshot.
  for (final size in const [
    Size(360, 640),
    Size(430, 932),
    Size(834, 1112),
    Size(1280, 800),
  ]) {
    testWidgets('the P0 journey lays out at ${size.width.toInt()} px wide', (
      tester,
    ) async {
      final navigator = await pumpApp(tester, size: size);

      navigator.pushNamed('/scan');
      await settle(tester);
      await tester.tap(find.text('Continue with a sample capture'));
      await settle(tester);
      await tester.tap(find.text('Use this capture'));
      await settle(tester);
      await scrollTo(tester, find.text('Training Assembly TA-1 (sample)'));
      await tester.tap(find.text('Training Assembly TA-1 (sample)'));
      await settle(tester);
      await tester.tap(find.text('Approve reference and continue'));
      await settle(tester);

      for (final view in const ['3D', 'Evidence', 'Live']) {
        await tester.tap(find.text(view));
        await settle(tester);
      }

      await tester.tap(find.bySemanticsLabel('Tools'));
      await settle(tester);
      await tester.tap(find.text('Share'));
      await settle(tester);
      expect(find.text('Nothing is shared'), findsOneWidget);
    });
  }
}
