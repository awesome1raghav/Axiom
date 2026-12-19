import 'dart:convert';
import 'dart:typed_data';

import 'package:axiom_server/src/generated/protocol.dart';
import 'package:axiom_server/src/provider_requests.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

void main() {
  test('Gemini checks model access and reads only answer text', () async {
    final calls = <String>[];
    final api = ProviderRequests(
      MockClient((request) async {
        calls.add(request.method);
        expect(request.url.host, 'generativelanguage.googleapis.com');
        expect(request.headers['x-goog-api-key'], 'demo-key');
        if (request.method == 'GET') {
          return http.Response('{"name":"models/gemini-3.5-flash-lite"}', 200);
        }
        expect(request.body, contains('What does this part do?'));
        expect(request.body, contains('Never invent'));
        return http.Response('''
      {"candidates":[{"content":{"parts":[
        {"text":"internal reasoning","thought":true},
        {"text":"It connects the two rails."}
      ]}}]}
      ''', 200);
      }),
    );
    await api.check('gemini', 'demo-key');
    expect(
      await api.answer(
        'gemini',
        'demo-key',
        'Context',
        'What does this part do?',
      ),
      'It connects the two rails.',
    );
    expect(calls, ['GET', 'POST']);
  });

  test('Groq uses a fixed chat endpoint with its own key', () async {
    final api = ProviderRequests(
      MockClient((request) async {
        expect(
          request.url.toString(),
          'https://api.groq.com/openai/v1/chat/completions',
        );
        expect(request.headers['authorization'], 'Bearer demo-groq');
        final payload = jsonDecode(request.body) as Map<String, dynamic>;
        expect(payload['model'], 'openai/gpt-oss-20b');
        expect(payload['messages'], hasLength(2));
        return http.Response(
          '{"choices":[{"message":{"content":"A guide rail."}}]}',
          200,
        );
      }),
    );
    expect(
      await api.answer('groq', 'demo-groq', 'Guide rail', 'What part?'),
      'A guide rail.',
    );
  });

  test(
    'Lens uploads the photo, searches by ID, and returns safe links',
    () async {
      final paths = <String>[];
      final api = ProviderRequests(
        MockClient((request) async {
          paths.add(request.url.path);
          expect(request.url.host, 'serpapi.com');
          if (request.url.path == '/image') {
            expect(request.method, 'POST');
            expect(
              request.headers['content-type'],
              startsWith('multipart/form-data'),
            );
            expect(
              request.bodyBytes,
              containsAllInOrder(utf8.encode('inspection.png')),
            );
            return http.Response('{"image_id":"temporary-id"}', 200);
          }
          expect(request.url.queryParameters['image_id'], 'temporary-id');
          return http.Response('''
      {"visual_matches":[
        {"title":"Similar bench clamp","link":"https://example.org/clamp","source":"Workshop"},
        {"title":"Invalid link","link":"javascript:alert(1)"},
        {"title":"Duplicate","link":"https://example.org/clamp"}
      ]}
      ''', 200);
        }),
      );
      final photo = Uint8List.fromList([137, 80, 78, 71, 13, 10, 26, 10, 1]);
      final matches = await api.searchPhoto('demo-serpapi', photo);
      expect(paths, ['/image', '/search.json']);
      expect(matches.single.title, 'Similar bench clamp');
      expect(matches.single.source, 'Workshop');
    },
  );

  test('errors return safe codes without upstream response text', () async {
    final api = ProviderRequests(
      MockClient((_) async {
        return http.Response(
          '{"error":"demo-key must not appear in the response"}',
          403,
        );
      }),
    );
    await expectLater(
      api.check('serpapi', 'demo-key'),
      throwsA(isA<AssistFailure>().having((e) => e.code, 'code', 'key')),
    );
  });
}
