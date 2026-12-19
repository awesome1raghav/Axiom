import 'package:axiom/core/answers/answer_service.dart';
import 'package:axiom/core/domain/domain.dart';
import 'package:axiom/core/ports/ports.dart';
import 'package:axiom/core/preview/preview_repositories.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final session = InspectionSession(
  id: 'test-session',
  title: 'Bench inspection',
  referenceId: 'ref-ta1',
  createdAt: DateTime.utc(2026),
  updatedAt: DateTime.utc(2026),
  saveState: SaveState.memoryOnly,
);

void main() {
  test(
    'answer context includes reference and marks the selected part',
    () async {
      final repository = LlmAnswerRepository(
        references: PreviewReferenceRepository(latency: Duration.zero),
        send: (context, question) async {
          expect(context, contains('Training Assembly TA-1'));
          expect(context, contains('[SELECTED]'));
          expect(context, contains('No image is attached'));
          expect(question, 'Describe this part.');
          return 'The housing supports the assembly.';
        },
      );
      final turn = await repository.ask(
        session: session,
        question: 'Describe this part.',
        componentId: 'cmp-ta1-housing',
      );
      expect(turn.status, TurnStatus.generated);
      expect(turn.status.label, 'Generated · unverified');
    },
  );

  test('missing evidence and provider failures remain visible', () async {
    final reference = PreviewReferenceRepository(latency: Duration.zero);
    final uncertain = await LlmAnswerRepository(
      references: reference,
      send: (_, _) async => 'unsupported: No torque figure is on file.',
    ).ask(session: session, question: 'What is the torque?');
    expect(uncertain.status, TurnStatus.uncertain);
    expect(uncertain.text, 'No torque figure is on file.');

    final failed = await LlmAnswerRepository(
      references: reference,
      send: (_, _) async =>
          throw const AxiomFailure('The provider refused the key.'),
    ).ask(session: session, question: 'Describe the housing.');
    expect(failed.status, TurnStatus.failed);
    expect(failed.text, 'The provider refused the key.');
  });

  test(
    'visual search can connect without changing the active chat provider',
    () {
      final container = ProviderContainer.test();
      final controller = container.read(answerServiceProvider.notifier);
      controller.connect(AnswerProvider.gemini, 'demo-gemini');
      controller.connect(AnswerProvider.groq, 'demo-groq');
      controller.connect(AnswerProvider.serpApi, 'demo-serpapi');
      expect(
        container.read(answerServiceProvider).provider,
        AnswerProvider.groq,
      );
      controller.disconnect(AnswerProvider.groq);
      expect(
        container.read(answerServiceProvider).provider,
        AnswerProvider.gemini,
      );
      controller.disconnect(AnswerProvider.gemini);
      expect(container.read(answerServiceProvider).isConfigured, isFalse);
      expect(
        container.read(answerServiceProvider).keyFor(AnswerProvider.serpApi),
        isNotNull,
      );
    },
  );
}
