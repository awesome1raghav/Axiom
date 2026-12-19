import 'package:axiom/core/domain/domain.dart';
import 'package:axiom/core/ports/ports.dart';
import 'package:axiom/core/preview/fixtures.dart';
import 'package:axiom/core/preview/preview_repositories.dart';
import 'package:axiom/core/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('fixtures', () {
    test('every fixture is marked as a sample', () {
      for (final reference in AxiomFixtures.references) {
        expect(reference.isSample, isTrue, reason: reference.id);
      }
      for (final source in AxiomFixtures.sources) {
        expect(source.isSample, isTrue, reason: source.id);
      }
      for (final guide in AxiomFixtures.guides) {
        expect(guide.isSample, isTrue, reason: guide.id);
      }
      for (final session in AxiomFixtures.sessions()) {
        expect(session.isSample, isTrue, reason: session.id);
        for (final item in session.evidence) {
          expect(item.isSample, isTrue, reason: item.id);
        }
      }
    });

    test('no sample guide claims to be approved', () {
      for (final guide in AxiomFixtures.guides) {
        expect(guide.isApproved, isFalse, reason: guide.id);
      }
    });

    test('a sample pairing never carries a confidence number', () {
      for (final session in AxiomFixtures.sessions()) {
        final match = session.match;
        if (match == null) continue;
        expect(match.confidence, isNull, reason: session.id);
      }
    });

    test('every component belongs to a reference that lists it', () {
      for (final component in AxiomFixtures.components) {
        final owner = AxiomFixtures.references.firstWhere(
          (r) => r.id == component.referenceId,
        );
        expect(owner.componentIds, contains(component.id));
      }
    });
  });

  group('evidence', () {
    test('a sample observation shows both badges, kind first', () {
      final item = EvidenceItem(
        id: 'e',
        sessionId: 's',
        kind: EvidenceKind.observed,
        summary: 'x',
        createdAt: DateTime.utc(2026),
        isSample: true,
      );
      expect(item.badges, ['Observed', 'Sample']);
    });

    test('only a confirmed revision is treated as trustworthy', () {
      for (final status in RevisionStatus.values) {
        expect(
          status.isTrustworthy,
          status == RevisionStatus.confirmed,
          reason: status.name,
        );
      }
    });
  });

  group('PreviewReferenceRepository', () {
    final repository = PreviewReferenceRepository(latency: Duration.zero);

    test('lists everything, including what cannot be opened', () async {
      final all = await repository.listReferences();
      expect(all.length, AxiomFixtures.references.length);
      expect(
        all.any((r) => !r.availability.canOpenSession),
        isTrue,
        reason: 'the unopenable entry must still be listed',
      );
    });

    test('filters by text and by category', () async {
      expect(
        (await repository.listReferences(query: 'TA-2')).single.id,
        'ref-ta2',
      );
      final electronics = await repository.listReferences(
        category: 'Electronics',
      );
      expect(electronics.single.id, 'ref-bb1');
    });

    test('an unknown id fails as not found, not as empty', () async {
      await expectLater(
        repository.reference('ref-nope'),
        throwsA(
          isA<AxiomFailure>().having(
            (f) => f.kind,
            'kind',
            FailureKind.notFound,
          ),
        ),
      );
    });

    test('sources that are not bundled come back marked missing', () async {
      final sources = await repository.sources(['src-ta2-changes']);
      expect(sources.single.status, SourceStatus.missing);
      expect(sources.single.canOpen, isFalse);
    });
  });

  group('PreviewSessionRepository', () {
    test('a new session is honest about where it lives', () async {
      final repository = PreviewSessionRepository(seed: []);
      addTearDown(repository.dispose);
      final created = await repository.createSession();
      expect(created.saveState, SaveState.memoryOnly);
      expect(created.isIdentified, isFalse);
      expect(created.revisionStatus, RevisionStatus.unknown);
    });

    test('saving never upgrades the save state', () async {
      final repository = PreviewSessionRepository(seed: []);
      addTearDown(repository.dispose);
      final created = await repository.createSession();
      final saved = await repository.save(
        created.copyWith(saveState: SaveState.savedLocally),
      );
      expect(saved.saveState, SaveState.memoryOnly);
    });

    test('the list is newest first and reacts to changes', () async {
      final repository = PreviewSessionRepository(seed: []);
      addTearDown(repository.dispose);
      final emissions = <int>[];
      final sub = repository.watchSessions().listen(
        (s) => emissions.add(s.length),
      );

      final first = await repository.createSession(title: 'First');
      await repository.createSession(title: 'Second');
      await repository.save(first.copyWith(title: 'First, edited'));

      await Future<void>.delayed(Duration.zero);
      final list = await repository.listSessions();
      expect(list.first.title, 'First, edited');
      expect(emissions.last, 2);

      await repository.delete(list.first.id);
      await Future<void>.delayed(Duration.zero);
      expect(emissions.last, 1);
      await sub.cancel();
    });

    test('reading a deleted session fails as not found', () async {
      final repository = PreviewSessionRepository(seed: []);
      addTearDown(repository.dispose);
      final created = await repository.createSession();
      await repository.delete(created.id);
      await expectLater(
        repository.session(created.id),
        throwsA(isA<AxiomFailure>()),
      );
    });
  });

  group('answers', () {
    test(
      'with no service connected, a question is kept, not answered',
      () async {
        const repository = UnavailableAnswerRepository();
        final session = AxiomFixtures.sessions().first;
        final turn = await repository.ask(
          session: session,
          question: 'What is this?',
        );
        expect(turn.status, TurnStatus.unavailable);
        expect(turn.evidenceIds, isEmpty);
        expect(turn.isSample, isFalse);
      },
    );
  });

  group('providers', () {
    test('the build declares nothing it has not built', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final capabilities = container.read(capabilitiesProvider);
      expect(capabilities.camera, CapabilityState.notBuilt);
      expect(capabilities.recognition, CapabilityState.notBuilt);
      expect(capabilities.answers, CapabilityState.notBuilt);
      expect(capabilities.cloudSync, CapabilityState.notBuilt);
      expect(capabilities.referenceCatalogue, CapabilityState.sample);
    });

    test(
      'a reference detail gathers its parts and keeps missing sources',
      () async {
        final container = ProviderContainer(
          overrides: [
            referenceRepositoryProvider.overrideWithValue(
              PreviewReferenceRepository(latency: Duration.zero),
            ),
          ],
        );
        addTearDown(container.dispose);

        final detail = await container.read(
          referenceDetailProvider('ref-ta1').future,
        );
        expect(detail.reference.id, 'ref-ta1');
        expect(detail.components, hasLength(5));
        expect(detail.guides, hasLength(1));
        expect(detail.sources, isNotEmpty);

        final ta2 = await container.read(
          referenceDetailProvider('ref-ta2').future,
        );
        expect(ta2.missingSources, hasLength(1));
      },
    );

    test('Home sees at most three recent sessions', () async {
      final many = [
        for (var i = 0; i < 5; i++)
          InspectionSession(
            id: 's$i',
            title: 'Session $i',
            createdAt: DateTime.utc(2026, 1, i + 1),
            updatedAt: DateTime.utc(2026, 1, i + 1),
            saveState: SaveState.memoryOnly,
          ),
      ];
      final container = ProviderContainer(
        overrides: [sessionsProvider.overrideWith((ref) => Stream.value(many))],
      );
      addTearDown(container.dispose);

      // Riverpod 3 disposes a provider nothing is listening to, so the read
      // below needs a live subscription to resolve against.
      final sub = container.listen(recentSessionsProvider, (_, _) {});
      addTearDown(sub.close);
      await container.read(sessionsProvider.future);
      expect(container.read(recentSessionsProvider).value, hasLength(3));
    });
  });
}
