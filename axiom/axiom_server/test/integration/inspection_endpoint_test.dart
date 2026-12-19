import 'package:axiom_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Inspection PostgreSQL', (sessions, endpoints) {
    test(
      'shared Live credentials are never issued to a signed-out caller',
      () async {
        await expectLater(
          endpoints.assist.liveToken(sessions),
          throwsA(
            isA<AssistFailure>().having(
              (failure) => failure.code,
              'code',
              'sign_in',
            ),
          ),
        );
      },
    );
    test('publishes the sample catalog without requiring an account', () async {
      final catalog = await endpoints.referenceCatalog.read(sessions);
      expect(catalog.references, isNotEmpty);
      expect(catalog.references.every((entry) => entry.isSample), isTrue);
      expect(catalog.components, isNotEmpty);
    });

    test('retains private observations and rejects stale saves', () async {
      TestSessionBuilder account(String id) => sessions.copyWith(
        authentication: AuthenticationOverride.authenticationInfo(id, {}),
      );
      final owner = account('inspection-owner');
      final other = account('inspection-other');
      final catalog = await endpoints.referenceCatalog.read(sessions);
      final component = catalog.components.firstWhere(
        (item) => item.description != null,
      );
      final now = DateTime.utc(2026, 1, 1);
      final initial = InspectionContent(
        title: 'Fixture inspection',
        referenceId: component.referenceId,
        revisionStatus: 'unconfirmed',
        captures: [
          InspectionCapture(
            captureId: 'sample',
            origin: 'sample',
            capturedAt: now,
            redactionState: 'notApplied',
          ),
        ],
        conversation: [],
        evidence: [],
        measurements: [],
        isReferenceOnly: false,
        isSample: false,
      );
      final created = await endpoints.inspection.create(owner, initial);
      final key = created.sessionKey;
      expect(created.content.captures.single.captureId, 'sample');
      final updated = initial.copyWith(
        selectedComponentId: component.id,
        evidence: [
          InspectionEvidence(
            evidenceId: 'observation',
            kind: 'userConfirmed',
            summary: 'Observed on the test bench.',
            createdAt: now,
            isSample: false,
          ),
        ],
        conversation: [
          InspectionTurn(
            turnId: 'question',
            role: 'person',
            text: 'What is this part?',
            status: 'answered',
            createdAt: now,
            evidenceIds: [],
            isSample: false,
          ),
        ],
      );
      final saved = await endpoints.inspection.save(
        owner,
        key,
        created.version,
        updated,
      );
      final resumed = await endpoints.inspection.read(
        account('inspection-owner'),
        key,
      );
      expect(resumed.version, saved.version);
      expect(resumed.content.evidence.single.evidenceId, 'observation');
      expect(resumed.content.conversation.single.turnId, 'question');
      expect(await endpoints.inspection.list(other), isEmpty);
      await expectLater(
        endpoints.inspection.read(other, key),
        throwsA(
          isA<InspectionFailure>().having((e) => e.code, 'code', 'missing'),
        ),
      );
      await expectLater(
        endpoints.inspection.save(owner, key, created.version, initial),
        throwsA(
          isA<InspectionFailure>().having((e) => e.code, 'code', 'conflict'),
        ),
      );
      final answer = await endpoints.inspection.referenceAnswer(
        owner,
        key,
        'What is this part?',
        component.id,
      );
      expect(answer?.text, component.description);
      expect(answer?.isSample, isTrue);
      expect(
        await endpoints.inspection.referenceAnswer(
          owner,
          key,
          'What failed in this object?',
          component.id,
        ),
        isNull,
      );
      await endpoints.inspection.delete(other, key);
      expect((await endpoints.inspection.list(owner)).single.sessionKey, key);
      await endpoints.inspection.delete(owner, key);
      expect(await endpoints.inspection.list(owner), isEmpty);
    });
  });
}
