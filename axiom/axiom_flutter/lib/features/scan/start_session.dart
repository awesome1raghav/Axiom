import 'package:axiom_client/axiom_client.dart' show VisualMatch;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/domain/domain.dart';
import '../../core/providers.dart';

/// Saves the reviewed capture and manual selection together.
Future<String> startSessionFromScan(
  WidgetRef ref, {
  CaptureRecord? capture,
  ObjectReference? reference,
  VisualMatch? webReference,
}) async {
  final saved = await ref
      .read(sessionRepositoryProvider)
      .createSession(
        referenceId: reference?.id,
        title:
            reference?.name ??
            (webReference == null
                ? 'Unidentified object'
                : webReference.title.substring(
                    0,
                    webReference.title.length.clamp(0, 160),
                  )),
        prepare: (draft) => draft.copyWith(
          captures: [
            if (capture != null) captureForSession(capture, draft.id),
          ],
          evidence: [
            if (capture != null)
              evidenceForCapture(
                capture,
                draft.id,
                visuallySearched: webReference != null,
              ),
            if (webReference != null)
              EvidenceItem(
                id: 'ev-web-reference-${draft.createdAt.microsecondsSinceEpoch}',
                sessionId: draft.id,
                kind: EvidenceKind.userConfirmed,
                summary:
                    'You approved a suggested web reference: ${webReference.title}\nSource: ${webReference.url}\nVisual similarity only; object identity and revision are unverified.',
                sourceId: webReference.url,
                createdAt: draft.createdAt,
                limitations:
                    'Approval selects a reference for discussion. It does not verify identity, revision, parts or a procedure.',
              ),
            if (reference != null)
              EvidenceItem(
                id: 'ev-reference-${draft.createdAt.microsecondsSinceEpoch}',
                sessionId: draft.id,
                kind: EvidenceKind.userConfirmed,
                summary: 'You chose ${reference.name} as the reference.',
                createdAt: draft.createdAt,
                limitations:
                    'Chosen by you. The physical revision is still unconfirmed.',
                isSample: reference.isSample,
              ),
          ],
          match: reference == null
              ? null
              : MatchCandidate(
                  referenceId: reference.id,
                  basis: MatchBasis.manualSelection,
                  limitations: 'Selected by you without comparing the capture.',
                ),
        ),
      );
  return saved.id;
}

CaptureRecord captureForSession(CaptureRecord capture, String sessionId) =>
    CaptureRecord(
      id: capture.id,
      sessionId: sessionId,
      origin: capture.origin,
      capturedAt: capture.capturedAt,
      localUri: capture.localUri,
      assetPath: capture.assetPath,
      redactionState: capture.redactionState,
      note: capture.note,
    );

EvidenceItem evidenceForCapture(
  CaptureRecord capture,
  String sessionId, {
  bool visuallySearched = false,
}) => EvidenceItem(
  id: 'ev-${capture.id}',
  sessionId: sessionId,
  kind: EvidenceKind.observed,
  summary: capture.isSample
      ? 'A sample capture was added in place of a photograph.'
      : 'You captured an image of the object.',
  captureId: capture.id,
  createdAt: capture.capturedAt,
  isSample: capture.isSample,
  limitations: visuallySearched
      ? 'Visual search returned similar images. Object identity and revision remain unverified.'
      : 'Nothing has analysed this capture.',
);
