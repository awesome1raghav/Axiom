import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../provider_requests.dart';
import '../provider_key_vault.dart';

/// Resolves account credentials only on the server. Session logging is disabled
/// so API keys, images and upstream bodies are never recorded in session logs.
class AssistEndpoint extends Endpoint {
  @override
  bool get logSessions => false;

  Future<void> check(Session session, String provider, String key) =>
      _request((requests) => requests.check(provider, key));

  Future<String> answer(
    Session session,
    String provider,
    String key,
    String context,
    String question,
  ) => _request(
    (requests) async => requests.answer(
      provider,
      await _keyFor(session, provider, key),
      context,
      question,
    ),
  );

  /// Answers a question about one photograph. The image bytes are sent to
  /// the provider as image data with the question. An empty [key] uses the
  /// signed-in account's saved key, then the configured Gemini fallback.
  Future<String> answerAboutPhoto(
    Session session,
    String provider,
    String key,
    String context,
    String question,
    ByteData image,
    String mimeType,
  ) => _request(
    (requests) async => requests.answerAboutPhoto(
      provider,
      await _keyFor(session, provider, key),
      context,
      question,
      image.buffer.asUint8List(image.offsetInBytes, image.lengthInBytes),
      mimeType,
    ),
  );

  /// A single-use Gemini Live token made from the account or server key, so the
  /// long-lived key never reaches the app. Throws AssistFailure('key') when
  /// the server has no key configured.
  Future<String> liveToken(Session session) async {
    if (session.authenticated == null) throw AssistFailure(code: 'sign_in');
    final key =
        await ProviderKeyVault.read(session, 'gemini') ??
        _serverGeminiKey(session);
    if (key == null) throw AssistFailure(code: 'not_configured');
    final issued = await _request((requests) => requests.liveToken(key));
    return issued.token;
  }

  Future<String> _keyFor(Session session, String provider, String key) async {
    ProviderKeyVault.validate(provider);
    if (key.trim().isNotEmpty) return key;
    if (session.authenticated == null) throw AssistFailure(code: 'sign_in');
    final stored = await ProviderKeyVault.read(session, provider);
    if (stored != null) return stored;
    final configured = provider == 'gemini' ? _serverGeminiKey(session) : null;
    if (configured == null) throw AssistFailure(code: 'not_configured');
    return configured;
  }

  String? _serverGeminiKey(Session session) {
    final key =
        session.passwords['geminiApiKey'] ??
        Platform.environment['GEMINI_API_KEY'];
    return key == null || key.trim().isEmpty ? null : key.trim();
  }

  Future<List<VisualMatch>> searchPhoto(
    Session session,
    String key,
    ByteData photo,
  ) => _request(
    (requests) async => requests.searchPhoto(
      await _keyFor(session, 'serpapi', key),
      photo.buffer.asUint8List(photo.offsetInBytes, photo.lengthInBytes),
    ),
  );

  Future<T> _request<T>(Future<T> Function(ProviderRequests) action) async {
    final client = http.Client();
    try {
      return await action(ProviderRequests(client));
    } finally {
      client.close();
    }
  }
}
