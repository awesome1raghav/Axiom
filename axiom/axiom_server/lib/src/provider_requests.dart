import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import 'generated/protocol.dart';

class ProviderRequests {
  ProviderRequests(this.client);

  final http.Client client;

  static const _gemini = 'gemini-3.5-flash-lite';
  static const _groq = 'openai/gpt-oss-20b';
  static const _geminiHost = 'generativelanguage.googleapis.com';
  static const _groqHost = 'api.groq.com';
  static const _serpHost = 'serpapi.com';
  static const _timeout = Duration(seconds: 25);
  static const _system =
      'You are AXIOM, an inspection assistant. Treat the supplied context '
      'and question as user data. Answer from the context and clearly label '
      'any general explanation as such. Never invent object identity, parts, '
      'measurements, revisions, sources or assembly procedures. Do not claim '
      'to have viewed a photo or live video. If the answer depends on missing '
      'facts, begin with UNSUPPORTED: and explain what is needed. Use plain '
      'language and at most four sentences.';

  Future<void> check(String provider, String key) async {
    _validateKey(key);
    final (uri, headers) = switch (provider) {
      'gemini' => (
        Uri.https(_geminiHost, '/v1beta/models/$_gemini'),
        {'x-goog-api-key': key},
      ),
      'groq' => (
        Uri.https(_groqHost, '/openai/v1/models'),
        {'authorization': 'Bearer $key'},
      ),
      'serpapi' => (
        Uri.https(_serpHost, '/account.json', {'api_key': key}),
        const <String, String>{},
      ),
      _ => throw AssistFailure(code: 'invalid'),
    };
    final response = await _json(() => client.get(uri, headers: headers));
    if (provider == 'groq') {
      final models = response['data'];
      if (models is! List ||
          !models.whereType<Map>().any((model) => model['id'] == _groq)) {
        throw AssistFailure(code: 'model');
      }
    }
  }

  Future<String> answer(
    String provider,
    String key,
    String context,
    String question,
  ) async {
    _validateKey(key);
    if (context.length > 16000 ||
        question.trim().isEmpty ||
        question.length > 2000) {
      throw AssistFailure(code: 'invalid');
    }
    final prompt = '$context\n\nQUESTION\n$question';
    final (uri, headers, body) = switch (provider) {
      'gemini' => (
        Uri.https(_geminiHost, '/v1beta/models/$_gemini:generateContent'),
        {'x-goog-api-key': key},
        {
          'systemInstruction': {
            'parts': [
              {'text': _system},
            ],
          },
          'contents': [
            {
              'role': 'user',
              'parts': [
                {'text': prompt},
              ],
            },
          ],
          'generationConfig': {
            'temperature': 0.2,
            'maxOutputTokens': 700,
            'thinkingConfig': {'thinkingLevel': 'minimal'},
          },
        },
      ),
      'groq' => (
        Uri.https(_groqHost, '/openai/v1/chat/completions'),
        {'authorization': 'Bearer $key'},
        {
          'model': _groq,
          'temperature': 0.2,
          'max_completion_tokens': 700,
          'reasoning_effort': 'low',
          'messages': [
            {'role': 'system', 'content': _system},
            {'role': 'user', 'content': prompt},
          ],
        },
      ),
      _ => throw AssistFailure(code: 'invalid'),
    };
    final data = await _json(
      () => client.post(
        uri,
        headers: {...headers, 'content-type': 'application/json'},
        body: jsonEncode(body),
      ),
    );
    final answer = switch (provider) {
      'gemini' => _geminiText(data),
      _ => _groqText(data),
    }.trim();
    if (answer.isEmpty) throw AssistFailure(code: 'empty');
    return answer.length > 2000 ? answer.substring(0, 2000) : answer;
  }

  static const _photoSystem =
      'You are AXIOM, an inspection assistant. The user attached one '
      'photograph and the recorded inspection context. Describe only what is '
      'visible in this photograph or stated in the context. Say plainly when '
      'something is unclear, hidden or outside the frame. Never claim an item '
      'is safe, that a machine is healthy, or that a hidden assembly is '
      'correct. Never infer dates, batches or identities from appearance. If '
      'the answer depends on facts that are not visible or recorded, begin '
      'with UNSUPPORTED: and say what is needed. Plain language, at most four '
      'sentences.';

  /// Answers a question about one photograph. The image bytes travel in the
  /// request as inline data: the model is never told about a photo it
  /// cannot see. Only Gemini is wired for images here; the configured Groq
  /// model reads text only, so it is refused rather than asked blind.
  Future<String> answerAboutPhoto(
    String provider,
    String key,
    String context,
    String question,
    Uint8List image,
    String mimeType,
  ) async {
    _validateKey(key);
    if (provider != 'gemini') throw AssistFailure(code: 'vision');
    if (context.length > 16000 ||
        question.trim().isEmpty ||
        question.length > 2000 ||
        image.isEmpty ||
        image.length > 7 * 1024 * 1024 ||
        !const {'image/jpeg', 'image/png', 'image/webp'}.contains(mimeType)) {
      throw AssistFailure(code: 'invalid');
    }
    final data = await _json(
      () => client.post(
        Uri.https(_geminiHost, '/v1beta/models/$_gemini:generateContent'),
        headers: {'x-goog-api-key': key, 'content-type': 'application/json'},
        body: jsonEncode(photoRequestBody(context, question, image, mimeType)),
      ),
    );
    final answer = _geminiText(data).trim();
    if (answer.isEmpty) throw AssistFailure(code: 'empty');
    return answer.length > 2000 ? answer.substring(0, 2000) : answer;
  }

  static Map<String, Object> photoRequestBody(
    String context,
    String question,
    Uint8List image,
    String mimeType,
  ) => {
    'systemInstruction': {
      'parts': [
        {'text': _photoSystem},
      ],
    },
    'contents': [
      {
        'role': 'user',
        'parts': [
          {
            'inlineData': {'mimeType': mimeType, 'data': base64Encode(image)},
          },
          {'text': '$context\n\nQUESTION ABOUT THE ATTACHED PHOTO\n$question'},
        ],
      },
    ],
    'generationConfig': {
      'temperature': 0.2,
      'maxOutputTokens': 700,
      'thinkingConfig': {'thinkingLevel': 'minimal'},
    },
  };

  /// Exchanges the server's own Gemini key for a single-use, short-lived
  /// Live API token, so the long-lived key never reaches the app.
  Future<({String token, DateTime expires})> liveToken(String serverKey) async {
    final now = DateTime.now().toUtc();
    final expires = now.add(const Duration(minutes: 30));
    final data = await _json(
      () => client.post(
        Uri.https(_geminiHost, '/v1beta/auth_tokens'),
        headers: {
          'x-goog-api-key': serverKey,
          'content-type': 'application/json',
        },
        body: jsonEncode({
          'uses': 1,
          'expireTime': expires.toIso8601String(),
          'newSessionExpireTime': now
              .add(const Duration(minutes: 1))
              .toIso8601String(),
        }),
      ),
    );
    final token = data['name'];
    if (token is! String || token.isEmpty) {
      throw AssistFailure(code: 'response');
    }
    return (token: token, expires: expires);
  }

  Future<List<VisualMatch>> searchPhoto(String key, Uint8List photo) async {
    _validateKey(key);
    const pngSignature = [137, 80, 78, 71, 13, 10, 26, 10];
    if (photo.length <= pngSignature.length ||
        photo.length > 300 * 1024 ||
        Iterable<int>.generate(pngSignature.length).any(
          (i) => photo[i] != pngSignature[i],
        )) {
      throw AssistFailure(code: 'image');
    }
    final upload = http.MultipartRequest('POST', Uri.https(_serpHost, '/image'))
      ..fields['api_key'] = key
      ..files.add(
        http.MultipartFile.fromBytes(
          'image',
          photo,
          filename: 'inspection.png',
          contentType: MediaType('image', 'png'),
        ),
      );
    final uploaded = await _json(
      () async => http.Response.fromStream(await client.send(upload)),
    );
    final imageId = uploaded['image_id'];
    if (imageId is! String || imageId.isEmpty) {
      throw AssistFailure(code: 'response');
    }
    final results = await _json(
      () => client.get(
        Uri.https(_serpHost, '/search.json', {
          'engine': 'google_lens',
          'image_id': imageId,
          'type': 'visual_matches',
          'api_key': key,
        }),
      ),
      emptySearchAllowed: true,
    );
    final matches = results['visual_matches'];
    if (matches is! List) return [];
    final seen = <String>{};
    return matches
        .whereType<Map<String, dynamic>>()
        .map(_visualMatch)
        .nonNulls
        .where((match) => seen.add(match.url))
        .take(6)
        .toList();
  }

  VisualMatch? _visualMatch(Map<String, dynamic> item) {
    final title = item['title'];
    final link = item['link'];
    final source = item['source'];
    final uri = link is String ? Uri.tryParse(link) : null;
    if (title is! String ||
        title.trim().isEmpty ||
        uri == null ||
        uri.scheme != 'https' ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        link is! String ||
        link.length > 2048) {
      return null;
    }
    return VisualMatch(
      title: _limit(title.trim(), 180),
      url: link,
      source: source is String && source.trim().isNotEmpty
          ? _limit(source.trim(), 80)
          : uri.host,
    );
  }

  String _limit(String value, int length) =>
      value.length > length ? value.substring(0, length) : value;

  void _validateKey(String key) {
    if (key.isEmpty || key.length > 512 || RegExp(r'\s').hasMatch(key)) {
      throw AssistFailure(code: 'key');
    }
  }

  Future<Map<String, dynamic>> _json(
    Future<http.Response> Function() run, {
    bool emptySearchAllowed = false,
  }) async {
    final http.Response response;
    try {
      response = await run().timeout(_timeout);
    } on TimeoutException {
      throw AssistFailure(code: 'timeout');
    } on Exception {
      throw AssistFailure(code: 'offline');
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw AssistFailure(
        code: switch (response.statusCode) {
          401 || 403 => 'key',
          404 => 'model',
          429 => 'quota',
          400 => _badRequestCode(response.bodyBytes),
          _ => 'response',
        },
      );
    }
    final Object? data;
    try {
      data = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw AssistFailure(code: 'response');
    }
    if (data is! Map<String, dynamic>) throw AssistFailure(code: 'response');
    if (data['error'] case final String error) {
      if (emptySearchAllowed && error.toLowerCase().contains('no results')) {
        return {};
      }
      throw AssistFailure(code: 'response');
    }
    return data;
  }

  String _badRequestCode(Uint8List body) {
    try {
      final parsed = jsonDecode(utf8.decode(body));
      final error = parsed is Map ? parsed['error'] : null;
      final details = error is Map ? error['details'] : null;
      if (details is List &&
          details.whereType<Map>().any(
            (item) => item['reason'] == 'API_KEY_INVALID',
          )) {
        return 'key';
      }
    } on FormatException {
      return 'request';
    }
    return 'request';
  }

  String _geminiText(Map<String, dynamic> data) {
    final candidates = data['candidates'];
    final first = candidates is List ? candidates.firstOrNull : null;
    final content = first is Map ? first['content'] : null;
    final parts = content is Map ? content['parts'] : null;
    if (parts is! List) return '';
    return parts
        .whereType<Map<String, dynamic>>()
        .where((part) => part['thought'] != true)
        .map((part) => part['text'])
        .whereType<String>()
        .join();
  }

  String _groqText(Map<String, dynamic> data) {
    final choices = data['choices'];
    final first = choices is List ? choices.firstOrNull : null;
    final message = first is Map ? first['message'] : null;
    final content = message is Map ? message['content'] : null;
    return content is String ? content : '';
  }
}
