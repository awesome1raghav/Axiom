import 'saved_connections_test.dart' show MemoryStore, restore;
import 'dart:typed_data';
import 'package:axiom/core/answers/answer_service.dart';
import 'package:axiom/core/domain/domain.dart';
import 'package:axiom/core/providers.dart';
import 'package:axiom_client/axiom_client.dart' show Client;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class RoutedGateway extends AssistGateway {
  RoutedGateway() : super(Client('https://example.invalid/'));
  AnswerProvider? used;
  String? usedKey;
  AttachedPhoto? photo;
  @override
  Future<String> answerAboutPhoto(
    AnswerProvider provider,
    String key,
    String context,
    String question,
    AttachedPhoto image,
  ) async {
    used = provider;
    usedKey = key;
    photo = image;
    return 'Fixture visual answer';
  }

  @override
  Future<String> answer(
    AnswerProvider provider,
    String key,
    String context,
    String question,
  ) async {
    used = provider;
    usedKey = key;
    return 'Fixture text answer';
  }
}

InspectionSession session(bool photo) => InspectionSession(
  id: 'routed',
  title: 'Object',
  createdAt: DateTime.utc(2026),
  updatedAt: DateTime.utc(2026),
  saveState: SaveState.memoryOnly,
  captures: [
    if (photo)
      CaptureRecord(
        id: 'image',
        sessionId: 'routed',
        origin: CaptureOrigin.camera,
        capturedAt: DateTime.utc(2026),
      ),
  ],
);
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'all three keys connected: Gemini receives pixels, Groq receives text',
    () async {
      final gateway = RoutedGateway();
      final c = ProviderContainer(
        overrides: [assistGatewayProvider.overrideWithValue(gateway)],
      );
      addTearDown(c.dispose);
      final settings = c.read(answerServiceProvider.notifier);
      settings.connect(AnswerProvider.gemini, 'fixture-gemini');
      settings.connect(AnswerProvider.groq, 'fixture-groq');
      settings.connect(AnswerProvider.serpApi, 'fixture-search');
      c
          .read(photoCacheProvider)
          .keep('image', Uint8List.fromList([255, 216, 255, 224, 1, 2, 3, 4]));
      final answer = await c
          .read(answerRepositoryProvider)
          .ask(session: session(true), question: 'What is this?');
      expect(answer.status, TurnStatus.generated);
      expect(gateway.used, AnswerProvider.gemini);
      expect(gateway.usedKey, 'fixture-gemini');
      expect(gateway.photo?.bytes.first, 255);
      await c
          .read(answerRepositoryProvider)
          .ask(session: session(false), question: 'Explain');
      expect(gateway.used, AnswerProvider.groq);
      expect(gateway.usedKey, 'fixture-groq');
      expect(
        c.read(answerServiceProvider).keyFor(AnswerProvider.serpApi),
        'fixture-search',
      );
    },
  );
  test(
    'restored connection metadata routes photos without downloading the saved key',
    () async {
      final gateway = RoutedGateway();
      final store = MemoryStore();
      await store.save(AnswerProvider.gemini, 'fixture-server-gemini');
      await store.save(AnswerProvider.groq, 'fixture-server-groq');
      final c = ProviderContainer(
        overrides: [
          assistGatewayProvider.overrideWithValue(gateway),
          credentialStoreProvider.overrideWithValue(store),
        ],
      );
      addTearDown(c.dispose);
      await restore(c);
      c
          .read(photoCacheProvider)
          .keep('image', Uint8List.fromList([255, 216, 255, 224, 1, 2, 3, 4]));
      await c
          .read(answerRepositoryProvider)
          .ask(session: session(true), question: 'Photo?');
      expect(gateway.used, AnswerProvider.gemini);
      expect(gateway.usedKey, '');
      expect(c.read(answerServiceProvider).keys, isEmpty);
      await c
          .read(answerRepositoryProvider)
          .ask(session: session(false), question: 'Text?');
      expect(gateway.used, AnswerProvider.groq);
      expect(gateway.usedKey, '');
    },
  );
  test('Groq alone cannot accidentally receive photo pixels', () async {
    final gateway = RoutedGateway();
    final c = ProviderContainer(
      overrides: [assistGatewayProvider.overrideWithValue(gateway)],
    );
    addTearDown(c.dispose);
    c
        .read(answerServiceProvider.notifier)
        .connect(AnswerProvider.groq, 'fixture-groq');
    c
        .read(photoCacheProvider)
        .keep('image', Uint8List.fromList([255, 216, 255, 224, 1, 2, 3, 4]));
    final answer = await c
        .read(answerRepositoryProvider)
        .ask(session: session(true), question: 'Photo?');
    expect(answer.status, TurnStatus.failed);
    expect(answer.text, contains('Connect Google Gemini'));
    expect(gateway.photo, isNull);
  });
}
