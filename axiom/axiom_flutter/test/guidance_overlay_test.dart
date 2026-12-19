// ignore: deprecated_member_use
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:axiom/app/tokens.dart';
import 'package:axiom/core/live/gs1.dart';
import 'package:axiom/core/live/tracker.dart';
import 'package:axiom/features/scan/guidance_overlay.dart';

// These are simulated detections fed to the real tracker and overlay. They
// prove the geometry and lifecycle rules; they are not a camera test.

const ean = '8901491101837';
final t0 = DateTime(2026, 12, 19, 10);
DateTime at(int ms) => t0.add(Duration(milliseconds: ms));

Detection code(double left, double top, {String raw = ean, double w = 0.2}) =>
    Detection(
      rawValue: raw,
      format: CodeFormat.ean13,
      bounds: Rect.fromLTWH(left, top, w, 0.1),
    );

Future<void> pumpOverlay(
  WidgetTester tester,
  List<Track> tracks, {
  Size view = const Size(400, 800),
  Size image = const Size(100, 200),
  bool mirrored = false,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = view;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    AxiomAppTheme(
      tokens: AxiomTokens.dark,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: GuidanceOverlay(
          tracks: tracks,
          imageSize: image,
          mirrored: mirrored,
        ),
      ),
    ),
  );
}

void main() {
  group('tracker', () {
    test('a code moving sideways keeps one track that follows it', () {
      final tracker = GuidanceTracker();
      final first = tracker.update([code(0.1, 0.4)], at(0));
      final id = first.single.id;
      final moved = tracker.update([code(0.25, 0.4)], at(100));
      expect(moved.single.id, id);
      expect(moved.single.bounds!.left, closeTo(0.25, 1e-9));
    });

    test('two identical codes are two tracks, never merged', () {
      final tracker = GuidanceTracker();
      final tracks = tracker.update([code(0.05, 0.4), code(0.7, 0.4)], at(0));
      expect(tracks, hasLength(2));
      expect(tracks.map((t) => t.id).toSet(), hasLength(2));

      // Both move right a little; each keeps its own identity.
      final ids = {for (final t in tracks) t.bounds!.left: t.id};
      final next = tracker.update([code(0.1, 0.4), code(0.75, 0.4)], at(100));
      final byLeft = {for (final t in next) t.bounds!.left: t.id};
      expect(byLeft[0.1], ids[0.05]);
      expect(byLeft[0.75], ids[0.7]);
    });

    test('a jump too far is a different object, not the same one moving', () {
      final tracker = GuidanceTracker();
      final a = tracker.update([code(0.0, 0.1)], at(0)).single.id;
      final b = tracker.update([code(0.7, 0.8)], at(100));
      expect(b.where((t) => t.bounds!.left == 0.7).single.id, isNot(a));
    });

    test('a code missing from consecutive frames is removed', () {
      final tracker = GuidanceTracker();
      tracker.update([
        code(0.1, 0.4),
        code(0.6, 0.4, raw: '4006381333931'),
      ], at(0));
      tracker.update([code(0.1, 0.4)], at(100));
      final after = tracker.update([code(0.1, 0.4)], at(200));
      expect(after, hasLength(1));
      expect(after.single.mark.rawValue, ean);
    });

    test('with no frames at all, the hold timeout clears it', () {
      final tracker = GuidanceTracker(hold: const Duration(milliseconds: 700));
      tracker.update([code(0.1, 0.4)], at(0));
      expect(tracker.prune(at(600)), hasLength(1));
      expect(tracker.prune(at(800)), isEmpty);
    });
  });

  group('projection and placement', () {
    test('cover cropping: a code in the cropped-away margin is not shown', () {
      // A wide frame in a tall view: cover crops the sides.
      expect(
        projectToView(
          const Rect.fromLTRB(0.0, 0.4, 0.02, 0.6),
          const Size(400, 200),
          const Size(200, 800),
        ),
        isNull,
      );
    });

    test('cover cropping: a centred code lands centred', () {
      final rect = projectToView(
        const Rect.fromLTRB(0.45, 0.45, 0.55, 0.55),
        const Size(400, 200),
        const Size(200, 800),
      )!;
      expect(rect.center.dx, closeTo(100, 0.01));
      expect(rect.center.dy, closeTo(400, 0.01));
    });

    test('mirroring flips the horizontal position', () {
      final rect = projectToView(
        const Rect.fromLTRB(0.1, 0.4, 0.3, 0.5),
        const Size(100, 200),
        const Size(400, 800),
        mirrored: true,
      )!;
      expect(rect.left, closeTo(280, 0.01));
      expect(rect.right, closeTo(360, 0.01));
    });

    test('label centres on the code and clamps at both edges', () {
      const view = Size(400, 800);
      const label = Size(200, 60);
      final mid = placeLabel(
        target: const Rect.fromLTWH(150, 300, 100, 40),
        label: label,
        view: view,
      );
      expect(mid.dx, 100);
      expect(mid.dy, 300 - 8 - 60);

      final left = placeLabel(
        target: const Rect.fromLTWH(0, 300, 40, 40),
        label: label,
        view: view,
      );
      expect(left.dx, 8);
      final right = placeLabel(
        target: const Rect.fromLTWH(370, 300, 30, 40),
        label: label,
        view: view,
      );
      expect(right.dx, 400 - 200 - 8);
    });

    test('label flips below a code at the top and stays on screen', () {
      final pos = placeLabel(
        target: const Rect.fromLTWH(100, 10, 100, 40),
        label: const Size(200, 60),
        view: const Size(400, 800),
      );
      expect(pos.dy, 58);
      final bottom = placeLabel(
        target: const Rect.fromLTWH(100, 10, 100, 785),
        label: const Size(200, 60),
        view: const Size(400, 800),
      );
      expect(bottom.dy, 800 - 60 - 8);
    });
  });

  group('overlay', () {
    testWidgets('the label follows its code horizontally and vertically', (
      tester,
    ) async {
      final tracker = GuidanceTracker();
      var tracks = tracker.update([code(0.05, 0.5)], at(0));
      await pumpOverlay(tester, tracks);
      final before = tester.getRect(find.byType(MarkLabel));

      // Move it the way a hand would: in small steps, right and up.
      tracks = tracker.update([code(0.2, 0.45)], at(50));
      tracks = tracker.update([code(0.35, 0.4)], at(100));
      await pumpOverlay(tester, tracks);
      final after = tester.getRect(find.byType(MarkLabel));

      expect(after.center.dx, greaterThan(before.center.dx));
      expect(after.top, lessThan(before.top));
      expect(after.left, greaterThanOrEqualTo(8));
      expect(after.right, lessThanOrEqualTo(400 - 8));
    });

    testWidgets('two identical codes get two labels', (tester) async {
      final tracker = GuidanceTracker();
      final tracks = tracker.update(
        [code(0.0, 0.2), code(0.6, 0.7)],
        at(0),
      );
      await pumpOverlay(tester, tracks);
      expect(find.byType(MarkLabel), findsNWidgets(2));
    });

    testWidgets('a lost code takes its label with it', (tester) async {
      final tracker = GuidanceTracker();
      await pumpOverlay(tester, tracker.update([code(0.2, 0.5)], at(0)));
      expect(find.byType(MarkLabel), findsOneWidget);
      await pumpOverlay(tester, tracker.prune(at(2000)));
      expect(find.byType(MarkLabel), findsNothing);
    });

    testWidgets('a reading with no position is not drawn on the picture', (
      tester,
    ) async {
      final tracker = GuidanceTracker();
      final tracks = tracker.update(
        [const Detection(rawValue: ean, format: CodeFormat.ean13)],
        at(0),
      );
      await pumpOverlay(tester, tracks);
      expect(find.byType(MarkLabel), findsNothing);
    });
  });
}
