import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../provider_requests.dart';

/// Every request uses its caller's key for a fixed provider. There are no
/// shared credentials, saved credentials or upstream bodies in session logs.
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
    (requests) => requests.answer(
      provider,
      _keyFor(session, provider, key),
      context,
      question,
    ),
  );

  /// Answers a question about one photograph. The image bytes are sent to
  /// the provider as image data with the question. An empty [key] uses the
  /// server's own `geminiApiKey` password, if one is configured.
  Future<String> answerAboutPhoto(
    Session session,
    String provider,
    String key,
    String context,
    String question,
    ByteData image,
    String mimeType,
  ) => _request(
    (requests) => requests.answerAboutPhoto(
      provider,
      _keyFor(session, provider, key),
      context,
      question,
      image.buffer.asUint8List(image.offsetInBytes, image.lengthInBytes),
      mimeType,
    ),
  );

  /// A single-use Gemini Live token made from the server's own key, so the
  /// long-lived key never reaches the app. Throws AssistFailure('key') when
  /// the server has no key configured.
  Future<String> liveToken(Session session) async {
    if (session.authenticated == null) throw AssistFailure(code: 'sign_in');
    final key = _serverGeminiKey(session);
    if (key == null) throw AssistFailure(code: 'not_configured');
    final issued = await _request((requests) => requests.liveToken(key));
    return issued.token;
  }

  String _keyFor(Session session, String provider, String key) {
    if (key.trim().isNotEmpty || provider != 'gemini') return key;
    final serverKey = _serverGeminiKey(session);
    if (serverKey != null && session.authenticated == null) {
      throw AssistFailure(code: 'sign_in');
    }
    return serverKey ?? key;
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
    (requests) => requests.searchPhoto(
      key,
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
