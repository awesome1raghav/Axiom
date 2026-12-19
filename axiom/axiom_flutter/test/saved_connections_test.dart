import 'dart:async';
import 'package:axiom/core/answers/answer_service.dart';
import 'package:axiom/core/ports/ports.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class MemoryStore implements ConnectionStore {
  final keys = <AnswerProvider, String>{};
  var preferred = AnswerProvider.gemini;
  SavedConnections get snapshot =>
      SavedConnections(keys.keys.toSet(), preferred);
  @override
  Future<SavedConnections> load() async => snapshot;
  @override
  Future<SavedConnections> save(AnswerProvider provider, String key) async {
    keys[provider] = key;
    if (provider.answersQuestions) preferred = provider;
    return snapshot;
  }

  @override
  Future<SavedConnections> remove(AnswerProvider provider) async {
    keys.remove(provider);
    if (preferred == provider) {
      preferred =
          keys.keys.where((p) => p.answersQuestions).firstOrNull ??
          AnswerProvider.gemini;
    }
    return snapshot;
  }

  @override
  Future<SavedConnections> select(AnswerProvider provider) async {
    preferred = provider;
    return snapshot;
  }
}

class DelayedStore extends MemoryStore {
  final pending = Completer<SavedConnections>();
  @override
  Future<SavedConnections> load() => pending.future;
}

class FailedDeleteStore extends MemoryStore {
  @override
  Future<SavedConnections> remove(AnswerProvider provider) async =>
      throw const AxiomFailure('Network unavailable');
}

Future<void> restore(ProviderContainer c) async {
  c.read(answerServiceProvider);
  await Future<void>.delayed(Duration.zero);
}

void main() {
  test(
    'three connections and text preference restore after app reopen without exposing keys',
    () async {
      final store = MemoryStore();
      final first = ProviderContainer(
        overrides: [credentialStoreProvider.overrideWithValue(store)],
      );
      await restore(first);
      final controller = first.read(answerServiceProvider.notifier);
      await controller.connectSecure(AnswerProvider.gemini, 'fixture-gemini');
      await controller.connectSecure(AnswerProvider.groq, 'fixture-groq');
      await controller.connectSecure(AnswerProvider.serpApi, 'fixture-search');
      expect(first.read(answerServiceProvider).keys, isEmpty);
      first.dispose();
      final second = ProviderContainer(
        overrides: [credentialStoreProvider.overrideWithValue(store)],
      );
      addTearDown(second.dispose);
      await restore(second);
      final config = second.read(answerServiceProvider);
      expect(config.savedProviders, AnswerProvider.values.toSet());
      expect(config.provider, AnswerProvider.groq);
      expect(config.keyFor(AnswerProvider.gemini), isNull);
      expect(config.credentialFor(AnswerProvider.gemini), '');
      await second
          .read(answerServiceProvider.notifier)
          .disconnectSecure(AnswerProvider.groq);
      expect(second.read(answerServiceProvider).savedProviders, {
        AnswerProvider.gemini,
        AnswerProvider.serpApi,
      });
      expect(store.keys.containsKey(AnswerProvider.groq), isFalse);
    },
  );
  test(
    'sign out clears connections and ignores an old account restore finishing later',
    () async {
      final store = DelayedStore();
      final c = ProviderContainer(
        overrides: [credentialStoreProvider.overrideWithValue(store)],
      );
      addTearDown(c.dispose);
      c.read(answerServiceProvider);
      await Future<void>.delayed(Duration.zero);
      c.updateOverrides([credentialStoreProvider.overrideWithValue(null)]);
      expect(c.read(answerServiceProvider).connectedProviders, isEmpty);
      store.pending.complete(
        const SavedConnections({AnswerProvider.gemini}, AnswerProvider.gemini),
      );
      await Future<void>.delayed(Duration.zero);
      expect(c.read(answerServiceProvider).connectedProviders, isEmpty);
    },
  );
  test(
    'failed deletion does not pretend a stored credential was removed',
    () async {
      final store = FailedDeleteStore();
      await store.save(AnswerProvider.gemini, 'fixture');
      final c = ProviderContainer(
        overrides: [credentialStoreProvider.overrideWithValue(store)],
      );
      addTearDown(c.dispose);
      await restore(c);
      await expectLater(
        c
            .read(answerServiceProvider.notifier)
            .disconnectSecure(AnswerProvider.gemini),
        throwsA(isA<AxiomFailure>()),
      );
      expect(
        c.read(answerServiceProvider).savedProviders,
        contains(AnswerProvider.gemini),
      );
    },
  );
  test('signed-out save is refused without retaining the key', () async {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    await expectLater(
      c
          .read(answerServiceProvider.notifier)
          .connectSecure(AnswerProvider.gemini, 'fixture'),
      throwsA(isA<AxiomFailure>()),
    );
    expect(c.read(answerServiceProvider).keys, isEmpty);
  });
}
