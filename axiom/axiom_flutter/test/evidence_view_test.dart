import 'package:axiom/core/domain/domain.dart';
import 'package:axiom/shared/widgets/evidence.dart';
import 'package:flutter_test/flutter_test.dart';
import 'screens_test.dart' show pumpApp;

void main() {
  testWidgets(
    'web reference remains visible in header and Reference filter with a real source link',
    (tester) async {
      final now = DateTime.utc(2026);
      final s = InspectionSession(
        id: 'web',
        title: 'Phone listing',
        createdAt: now,
        updatedAt: now,
        saveState: SaveState.memoryOnly,
        evidence: [
          EvidenceItem(
            id: 'ev-web-reference-1',
            sessionId: 'web',
            kind: EvidenceKind.userConfirmed,
            summary:
                'You approved a suggested web reference: Phone listing\nSource: https://example.com/phone\nVisual similarity only; object identity and revision are unverified.',
            sourceId: 'https://example.com/phone',
            createdAt: now,
            limitations: 'Unverified identity',
          ),
        ],
      );
      final nav = await pumpApp(tester, sessions: [s]);
      nav.pushNamed('/sessions/web');
      await tester.pumpAndSettle();
      expect(
        find.text('WEB REFERENCE SELECTED · EXACT MODEL UNVERIFIED'),
        findsOneWidget,
      );
      await tester.tap(find.text('Evidence'));
      await tester.pumpAndSettle();
      expect(find.byType(EvidenceSourceLink), findsOneWidget);
      expect(find.text('Open source · example.com'), findsOneWidget);
      await tester.tap(find.text('Reference'));
      await tester.pumpAndSettle();
      expect(find.text('Phone listing'), findsWidgets);
      expect(find.text('1 matching records'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
