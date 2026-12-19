import 'dart:async';

import 'package:axiom_client/axiom_client.dart' as api;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/domain.dart';
import '../ports/ports.dart';

enum AnswerProvider {
  gemini('Google Gemini', 'gemini'),
  groq('Groq', 'groq'),
  serpApi('SerpApi Google Lens', 'serpapi');

  const AnswerProvider(this.label, this.id);

  final String label;
  final String id;
  bool get answersQuestions => this != serpApi;
}

class SavedConnections {
  const SavedConnections(
    this.providers,
    this.textProvider, {
    this.vaultReady = true,
  });
  final Set<AnswerProvider> providers;
  final AnswerProvider textProvider;
  final bool vaultReady;
}

abstract interface class ConnectionStore {
  Future<SavedConnections> load();
  Future<SavedConnections> save(AnswerProvider provider, String key);
  Future<SavedConnections> remove(AnswerProvider provider);
  Future<SavedConnections> select(AnswerProvider provider);
}

/// Runtime binds this to the signed-in account. No browser key persistence.
final credentialStoreProvider = Provider<ConnectionStore?>((ref) => null);

@immutable
class AnswerServiceConfig {
  const AnswerServiceConfig({
    this.provider = AnswerProvider.gemini,
    this.keys = const {},
    this.savedProviders = const {},
    this.loading = false,
    this.loadError,
  });
  final AnswerProvider provider;

  /// Development-only memory keys. Saved account credentials are never returned.
  final Map<AnswerProvider, String> keys;
  final Set<AnswerProvider> savedProviders;
  final bool loading;
  final String? loadError;
  String? keyFor(AnswerProvider provider) => keys[provider];

  /// Empty means resolve this account's key on Serverpod, never a real key.
  String? credentialFor(AnswerProvider provider) =>
      keys[provider] ?? (savedProviders.contains(provider) ? '' : null);
  Set<AnswerProvider> get connectedProviders => {
    ...keys.keys,
    ...savedProviders,
  };
  bool get isConfigured => credentialFor(provider) != null;
}

class AnswerServiceController extends Notifier<AnswerServiceConfig> {
  ConnectionStore? _store;
  int _generation = 0;
  @override
  AnswerServiceConfig build() {
    _store = ref.watch(credentialStoreProvider);
    final generation = ++_generation;
    ref.onDispose(() => _generation++);
    final store = _store;
    if (store != null) scheduleMicrotask(() => _restore(store, generation));
    return AnswerServiceConfig(loading: store != null);
  }

  AnswerServiceConfig _snapshot(SavedConnections value) {
    if (!value.vaultReady) {
      throw const AxiomFailure(
        'Secure connection storage is not configured on this server. Your saved keys have not been changed.',
      );
    }
    return AnswerServiceConfig(
      provider: value.textProvider,
      savedProviders: Set.unmodifiable(value.providers),
    );
  }

  Future<void> _restore(ConnectionStore store, int generation) async {
    try {
      final saved = await store.load();
      if (generation == _generation) state = _snapshot(saved);
    } catch (_) {
      if (generation == _generation) {
        state = const AnswerServiceConfig(
          loadError:
              'Could not restore saved connections. Check your sign-in and try again.',
        );
      }
    }
  }

  Future<void> reload() async {
    final store = _store;
    if (store == null) return;
    final generation = ++_generation;
    state = AnswerServiceConfig(
      provider: state.provider,
      savedProviders: state.savedProviders,
      loading: true,
    );
    await _restore(store, generation);
  }

  Future<void> _change(
    Future<SavedConnections> Function(ConnectionStore) action,
  ) async {
    final store = _store;
    if (store == null) {
      throw const AxiomFailure(
        'Sign in to securely save your provider connections.',
      );
    }
    if (state.loading) {
      throw const AxiomFailure(
        'Wait for your saved connections to finish loading.',
      );
    }
    final generation = _generation;
    final value = await action(store);
    if (generation != _generation) {
      throw const AxiomFailure(
        'Your account changed. Connect again in the current account.',
      );
    }
    state = _snapshot(value);
  }

  Future<void> connectSecure(AnswerProvider provider, String key) =>
      _change((store) => store.save(provider, key));
  Future<void> disconnectSecure(AnswerProvider provider) =>
      _change((store) => store.remove(provider));
  Future<void> useSecure(AnswerProvider provider) =>
      _change((store) => store.select(provider));
  // Kept for explicit development fixtures; production Settings uses secure calls.
  void connect(AnswerProvider provider, String key) =>
      state = AnswerServiceConfig(
        provider: provider.answersQuestions ? provider : state.provider,
        keys: Map.unmodifiable({...state.keys, provider: key.trim()}),
        savedProviders: state.savedProviders,
      );
  void use(AnswerProvider provider) {
    if (!provider.answersQuestions || state.credentialFor(provider) == null) {
      return;
    }
    state = AnswerServiceConfig(
      provider: provider,
      keys: state.keys,
      savedProviders: state.savedProviders,
    );
  }

  void disconnect(AnswerProvider provider) {
    final remaining = {...state.keys}..remove(provider);
    final saved = {...state.savedProviders}..remove(provider);
    final next = state.provider == provider
        ? {
            ...remaining.keys,
            ...saved,
          }.where((p) => p.answersQuestions).firstOrNull
        : state.provider;
    state = AnswerServiceConfig(
      provider: next ?? AnswerProvider.gemini,
      keys: Map.unmodifiable(remaining),
      savedProviders: saved,
    );
  }
}

final answerServiceProvider =
    NotifierProvider<AnswerServiceController, AnswerServiceConfig>(
      AnswerServiceController.new,
    );

class AssistGateway {
  const AssistGateway(this.client);

  final api.Client client;

  Future<void> check(AnswerProvider provider, String key) =>
      _request(() => client.assist.check(provider.id, key));

  Future<String> answer(
    AnswerProvider provider,
    String key,
    String context,
    String question,
  ) =>
      _request(() => client.assist.answer(provider.id, key, context, question));

  /// Sends the photograph itself with the question.
  Future<String> answerAboutPhoto(
    AnswerProvider provider,
    String key,
    String context,
    String question,
    AttachedPhoto photo,
  ) => _request(
    () => client.assist.answerAboutPhoto(
      provider.id,
      key,
      context,
      question,
      ByteData.sublistView(photo.bytes),
      photo.mimeType,
    ),
  );

  /// A single-use Live token from the server's own key.
  Future<String> liveToken() => _request(() => client.assist.liveToken());

  Future<List<api.VisualMatch>> searchPhoto(String key, ByteData photo) =>
      _request(() => client.assist.searchPhoto(key, photo));

  SavedConnections _saved(api.ProviderConnections value) => SavedConnections(
    value.providers
        .map((id) => AnswerProvider.values.firstWhere((p) => p.id == id))
        .toSet(),
    AnswerProvider.values.firstWhere((p) => p.id == value.textProvider),
    vaultReady: value.vaultReady,
  );
  Future<SavedConnections> savedConnections() async =>
      _saved(await _request(() => client.providerConnection.status()));
  Future<SavedConnections> saveConnection(
    AnswerProvider provider,
    String key,
  ) async => _saved(
    await _request(() => client.providerConnection.save(provider.id, key)),
  );
  Future<SavedConnections> removeConnection(AnswerProvider provider) async =>
      _saved(
        await _request(() => client.providerConnection.remove(provider.id)),
      );
  Future<SavedConnections> selectConnection(AnswerProvider provider) async =>
      _saved(
        await _request(() => client.providerConnection.select(provider.id)),
      );

  Future<T> _request<T>(Future<T> Function() send) async {
    try {
      return await send().timeout(const Duration(seconds: 55));
    } on api.AssistFailure catch (error) {
      throw AxiomFailure(switch (error.code) {
        'key' =>
          'The provider refused the key. Check the key and its permissions.',
        'model' => 'This key cannot access the configured model.',
        'quota' =>
          'The provider reached its rate or account limit. Check your quota.',
        'timeout' => 'The provider did not reply in time. Try again.',
        'offline' => 'AXIOM could not reach the provider. Try again.',
        'empty' => 'The provider returned no answer. Try a shorter question.',
        'image' => 'This photo could not be prepared for visual search.',
        'vision' =>
          'The selected provider reads text only, so the photo was not '
              'sent. Choose Google Gemini in Settings → AI services to ask '
              'about photos.',
        'not_configured' =>
          'This provider has no saved connection. Connect it in Settings.',
        'vault_config' =>
          'Secure connection storage is not configured on the server. Contact the app owner.',
        'sign_in' => 'Sign in to use AXIOM’s server-configured AI service.',
        'request' =>
          'The provider rejected the request. Check the key, account access, and model availability.',
        'invalid' => 'This request is too long or has missing details.',
        _ => 'The provider returned an unexpected response. Try again.',
      });
    } on TimeoutException {
      throw const AxiomFailure('This request timed out. Try again.');
    } on api.ServerpodClientException {
      throw const AxiomFailure('Could not reach the AXIOM provider service.');
    }
  }
}

/// Evaluates questions over the recorded context. The caller supplies the
/// already selected server-side transport, so tests need no credentials.
class LlmAnswerRepository implements AnswerRepository {
  const LlmAnswerRepository({
    required this.references,
    required this.send,
    this.photoFor,
    this.sendWithPhoto,
  });

  final ReferenceRepository references;
  final Future<String> Function(String context, String question) send;

  /// The pixels of the capture a question is about, if this device still
  /// has them. When it returns a photo, the photo itself is sent.
  final Future<AttachedPhoto?> Function(InspectionSession session)? photoFor;

  final Future<String> Function(
    String context,
    String question,
    AttachedPhoto photo,
  )?
  sendWithPhoto;

  @override
  CapabilityState get state => CapabilityState.ready;

  @override
  Future<ConversationTurn> ask({
    required InspectionSession session,
    required String question,
    String? componentId,
  }) async {
    ConversationTurn turn(String text, TurnStatus status) => ConversationTurn(
      id: 'turn-${DateTime.now().microsecondsSinceEpoch}',
      sessionId: session.id,
      role: TurnRole.axiom,
      text: text,
      status: status,
      componentId: componentId,
      createdAt: DateTime.now(),
    );

    final String context;
    try {
      context = await _contextFor(session, componentId);
    } on Exception {
      return turn(
        'The reference could not be read. Try again.',
        TurnStatus.failed,
      );
    }

    // A question in a session with a photograph goes with that
    // photograph's pixels. If they are gone, the answer says no photo was
    // seen instead of letting the model imply it looked.
    AttachedPhoto? photo;
    var photoMissing = false;
    try {
      if (session.captures.isNotEmpty) {
        photo = await photoFor?.call(session);
        photoMissing = photo == null || sendWithPhoto == null;
      }
      final reply =
          (photo != null && sendWithPhoto != null
                  ? await sendWithPhoto!(
                      '$context\nThe attached photo is capture ${photo.captureId}.',
                      question,
                      photo,
                    )
                  : await send(
                      '$context\nNo image is attached to this request.',
                      question,
                    ))
              .trim();
      final marker = RegExp(r'^UNSUPPORTED\b[:.]?\s*', caseSensitive: false);
      if (marker.hasMatch(reply)) {
        final detail = reply.replaceFirst(marker, '');
        return turn(
          detail.isEmpty
              ? 'The inspection lacks enough evidence to answer.'
              : detail,
          TurnStatus.uncertain,
        );
      }
      if (reply.isEmpty) {
        return turn(
          'The answer service returned no answer.',
          TurnStatus.failed,
        );
      }
      return turn(
        photoMissing
            ? '$reply\n\nNo photo was sent with this question: this '
                  'device no longer holds the capture\'s image, so the answer '
                  'uses only the recorded text.'
            : reply,
        TurnStatus.generated,
      );
    } on AxiomFailure catch (failure) {
      return turn(failure.message, TurnStatus.failed);
    } on Exception {
      return turn(
        'The answer service could not be reached.',
        TurnStatus.failed,
      );
    }
  }

  Future<String> _contextFor(
    InspectionSession session,
    String? componentId,
  ) async {
    final lines = <String>[
      'Session: ${session.title}',
      'Revision status: ${session.revisionStatus.label}',
      'Captures: ${session.captures.length}.',
    ];
    if (session.referenceId case final id?) {
      final reference = await references.reference(id);
      final components = await references.components(id);
      lines.add(
        'Reference: ${reference.name} ${reference.designation} '
        '${reference.isSample ? "(sample)" : ""}',
      );
      for (final part in components.take(40)) {
        final selected = part.id == componentId ? ' [SELECTED]' : '';
        lines.add(
          '- ${part.name}$selected: ${part.description ?? "No description"}',
        );
      }
      final sources = await references.sources(reference.sourceIds);
      for (final source in sources.take(12)) {
        lines.add('Source: ${source.title} [${source.status.name}]');
      }
    } else {
      lines.add(
        session.approvedWebReference == null
            ? 'No object reference selected.'
            : 'User approved an unverified web reference for discussion. Do not treat its listing as proof of identity, revision, parts or procedures.',
      );
    }
    for (final item
        in session.evidence.reversed
            .where(
              (item) => item.kind != EvidenceKind.inferred,
            )
            .take(12)) {
      lines.add('Evidence [${item.kind.label}]: ${item.summary}');
    }
    final context = lines.join('\n');
    return context.length > 15000 ? context.substring(0, 15000) : context;
  }
}

/// One photograph sent with a question.
@immutable
class AttachedPhoto {
  const AttachedPhoto({
    required this.captureId,
    required this.bytes,
    required this.mimeType,
  });

  final String captureId;
  final Uint8List bytes;
  final String mimeType;
}
