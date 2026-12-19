import 'dart:convert';
import 'dart:typed_data';

import 'package:axiom_server/src/generated/protocol.dart';
import 'package:axiom_server/src/provider_requests.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

// These inspect the outgoing provider request with a mock HTTP client. They
// prove what AXIOM sends; they do not prove the provider's reply.

void main() {
  final photo = Uint8List.fromList(List<int>.generate(64, (i) => i));

  test('a photo question sends the photograph itself as image data', () async {
    late Map<String, dynamic> sent;
    final api = ProviderRequests(
      MockClient((request) async {
        expect(request.url.path, endsWith(':generateContent'));
        expect(request.headers['x-goog-api-key'], 'demo-key');
        sent = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response(
          '{"candidates":[{"content":{"parts":[{"text":"A blue valve."}]}}]}',
          200,
        );
      }),
    );
    final answer = await api.answerAboutPhoto(
      'gemini',
      'demo-key',
      'Session: Pump',
      'What is in this photo?',
      photo,
      'image/jpeg',
    );
    expect(answer, 'A blue valve.');
    final parts = (sent['contents'] as List).single['parts'] as List;
    final inline = parts.first['inlineData'] as Map;
    expect(inline['mimeType'], 'image/jpeg');
    expect(base64Decode(inline['data'] as String), photo);
    expect(parts.last['text'], contains('What is in this photo?'));
  });

  test('a text-only provider is refused rather than asked blind', () async {
    final api = ProviderRequests(
      MockClient((_) async => fail('no request should be sent')),
    );
    expect(
      () => api.answerAboutPhoto(
        'groq',
        'demo-key',
        'c',
        'q',
        photo,
        'image/jpeg',
      ),
      throwsA(isA<AssistFailure>().having((f) => f.code, 'code', 'vision')),
    );
  });

  test('an empty or unsupported image is rejected before sending', () async {
    final api = ProviderRequests(
      MockClient((_) async => fail('no request should be sent')),
    );
    expect(
      () => api.answerAboutPhoto(
        'gemini',
        'demo-key',
        'c',
        'q',
        Uint8List(0),
        'image/jpeg',
      ),
      throwsA(isA<AssistFailure>()),
    );
    expect(
      () => api.answerAboutPhoto(
        'gemini',
        'demo-key',
        'c',
        'q',
        photo,
        'image/gif',
      ),
      throwsA(isA<AssistFailure>()),
    );
  });

  test(
    'a Live token is requested with the server key and is single-use',
    () async {
      late Map<String, dynamic> sent;
      final api = ProviderRequests(
        MockClient((request) async {
          expect(request.url.path, '/v1beta/auth_tokens');
          expect(request.headers['x-goog-api-key'], 'server-key');
          sent = jsonDecode(request.body) as Map<String, dynamic>;
          return http.Response('{"name":"auth_tokens/abc"}', 200);
        }),
      );
      final issued = await api.liveToken('server-key');
      expect(issued.token, 'auth_tokens/abc');
      expect(sent['uses'], 1);
      expect(sent['expireTime'], isA<String>());
      expect(sent['newSessionExpireTime'], isA<String>());
    },
  );
}
