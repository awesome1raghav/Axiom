import 'dart:typed_data';

import 'package:axiom/core/answers/answer_service.dart';
import 'package:axiom/core/answers/server_routes.dart';
import 'package:axiom/core/domain/domain.dart';
import 'package:axiom/core/preview/preview_repositories.dart';
import 'package:axiom/core/ports/ports.dart';
import 'package:flutter_test/flutter_test.dart';

// How a session question picks and attaches its photo. The outgoing
// provider request is tested in axiom_server.

final jpeg = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 1, 2, 3, 4]);

InspectionSession sessionWith({bool capture = true}) => InspectionSession(
  id: 's1',
  title: 'Pump',
  createdAt: DateTime(2026, 12, 20),
  updatedAt: DateTime(2026, 12, 20),
  saveState: SaveState.memoryOnly,
  captures: [
    if (capture)
      CaptureRecord(
        id: 'photo-1',
        sessionId: 's1',
        origin: CaptureOrigin.camera,
        capturedAt: DateTime(2026, 12, 20),
      ),
  ],
);

void main() {
  test(
    'a failed photo load returns a visible error rather than escaping',
    () async {
      final repository = LlmAnswerRepository(
        references: PreviewReferenceRepository(),
        send: (_, _) async => fail('an unavailable image must not be sent'),
        photoFor: (_) async => throw const AxiomFailure(
          'The photo could not be loaded. Retry capture.',
        ),
      );
      final turn = await repository.ask(
        session: sessionWith(),
        question: 'What is this?',
      );
      expect(turn.status, TurnStatus.failed);
      expect(turn.text, contains('photo could not be loaded'));
    },
  );
  test('a session question with a held photo is sent with it', () async {
    AttachedPhoto? received;
    final repository = LlmAnswerRepository(
      references: PreviewReferenceRepository(),
      send: (_, _) async => fail('text-only path must not be used'),
      photoFor: (_) async => AttachedPhoto(
        captureId: 'photo-1',
        bytes: jpeg,
        mimeType: 'image/jpeg',
      ),
      sendWithPhoto: (context, question, photo) async {
        received = photo;
        expect(context, contains('capture photo-1'));
        return 'A valve.';
      },
    );
    final turn = await repository.ask(
      session: sessionWith(),
      question: 'What?',
    );
    expect(received!.bytes, jpeg);
    expect(turn.text, 'A valve.');
  });

  test('a photo that is no longer held is not implied to be seen', () async {
    final repository = LlmAnswerRepository(
      references: PreviewReferenceRepository(),
      send: (_, _) async => 'It is a pump.',
      photoFor: (_) async => null,
      sendWithPhoto: (_, _, _) async => fail('no photo to send'),
    );
    final turn = await repository.ask(
      session: sessionWith(),
      question: 'What?',
    );
    expect(turn.text, contains('No photo was sent'));
  });

  test('image type is read from the bytes', () {
    expect(sniffImageType(jpeg), 'image/jpeg');
    expect(sniffImageType(Uint8List.fromList([1, 2, 3, 4])), isNull);
  });
}
