import 'dart:convert';
import 'dart:typed_data';
import 'package:axiom/app/axiom_app.dart';
import 'package:axiom/core/answers/answer_service.dart';
import 'package:axiom/core/domain/domain.dart';
import 'package:axiom/core/preview/preview_repositories.dart';
import 'package:axiom/core/providers.dart';
import 'package:axiom/features/scan/scan_state.dart';
import 'package:axiom/features/scan/visual_reference.dart';
import 'package:axiom_client/axiom_client.dart' show Client, VisualMatch;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final phone = VisualMatch(
  title: 'Vivo Y400 Pro 5G',
  url: 'https://example.com/phone',
  source: 'Example',
);
final accessory = VisualMatch(
  title: 'Case for Vivo Y400 Pro',
  url: 'https://example.com/case',
  source: 'Example',
);

class CapturedScan extends ScanController {
  @override
  ScanState build() => ScanState(
    phase: ScanPhase.captured,
    capture: CaptureRecord(
      id: 'photo',
      sessionId: '',
      origin: CaptureOrigin.camera,
      capturedAt: DateTime.utc(2026),
    ),
  );
}

class SearchGateway extends AssistGateway {
  SearchGateway() : super(Client('https://example.invalid/'));
  @override
  Future<List<VisualMatch>> searchPhoto(String key, ByteData photo) async => [
    accessory,
    phone,
  ];
}

void main() {
  test(
    'prefers product listing over an accessory without claiming identity',
    () {
      expect(suggestVisualReference([accessory, phone]), same(phone));
      expect(suggestVisualReference([accessory]), same(accessory));
      expect(suggestVisualReference([]), isNull);
    },
  );
  test('prefers a product listing over social reviews', () {
    final social = VisualMatch(
      title: 'The all new Vivo just launched! Review',
      url: 'https://www.instagram.com/reel/example',
      source: 'Instagram',
    );
    expect(suggestVisualReference([social, accessory, phone]), same(phone));
  });
  test('ignores unsafe or empty source results', () {
    expect(
      suggestVisualReference([
        VisualMatch(title: 'Bad', url: 'javascript:alert(1)', source: ''),
      ]),
      isNull,
    );
    expect(
      suggestVisualReference([
        VisualMatch(title: '', url: 'https://example.com', source: ''),
      ]),
      isNull,
    );
  });
  testWidgets('search selects automatically but creates nothing until approval', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(430, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final sessions = PreviewSessionRepository(seed: []);
    addTearDown(sessions.dispose);
    final container = ProviderContainer(
      overrides: [
        sessionRepositoryProvider.overrideWithValue(sessions),
        referenceRepositoryProvider.overrideWithValue(
          PreviewReferenceRepository(latency: Duration.zero),
        ),
        scanControllerProvider.overrideWith(CapturedScan.new),
        assistGatewayProvider.overrideWithValue(SearchGateway()),
      ],
    );
    addTearDown(container.dispose);
    container
        .read(answerServiceProvider.notifier)
        .connect(AnswerProvider.serpApi, 'test-key');
    container
        .read(photoCacheProvider)
        .keep(
          'photo',
          base64Decode(
            'iVBORw0KGgoAAAANSUhEUgAAAAIAAAACCAYAAABytg0kAAAAEUlEQVR4nGP4z8DwH4QZYAwAR8oH+WdZbrcAAAAASUVORK5CYII=',
          ),
        );
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const AxiomApp()),
    );
    await tester.pumpAndSettle();
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .pushNamed('/scan/match');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Send photo to Google Lens'));
    await tester.runAsync(() async {
      await tester.tap(find.text('Send photo to Google Lens'));
      await Future<void>.delayed(const Duration(milliseconds: 150));
    });
    await tester.pumpAndSettle();
    expect(
      find.text('Suggested reference · awaiting your approval'),
      findsOneWidget,
    );
    expect(await sessions.listSessions(), isEmpty);
    expect(
      find.text('Selected suggestion · awaiting approval'),
      findsOneWidget,
    );
    await tester.tap(find.text('Approve reference and continue'));
    await tester.pumpAndSettle();
    final saved = (await sessions.listSessions()).single;
    expect(saved.title, phone.title);
    expect(saved.approvedWebReference?.sourceId, phone.url);
    expect(saved.revisionStatus, isNot(RevisionStatus.confirmed));
    expect(saved.referenceId, isNull); // No fabricated catalogue entry.
    expect(tester.takeException(), isNull);
  });
}
