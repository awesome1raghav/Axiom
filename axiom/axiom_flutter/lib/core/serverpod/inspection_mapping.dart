import 'package:axiom_client/axiom_client.dart' as api;

import '../domain/domain.dart';

api.InspectionContent encodeInspection(InspectionSession session) {
  final match = session.match;
  return api.InspectionContent(
    title: session.title,
    referenceId: session.referenceId,
    revisionStatus: session.revisionStatus.name,
    match: match == null
        ? null
        : api.InspectionMatch(
            referenceId: match.referenceId,
            basis: match.basis.name,
            confidence: match.confidence,
            observedEvidenceIds: match.observedEvidenceIds,
            revisionStatus: match.revisionStatus.name,
            limitations: match.limitations,
          ),
    captures: [
      for (final capture in session.captures)
        api.InspectionCapture(
          captureId: capture.id,
          origin: capture.origin.name,
          capturedAt: capture.capturedAt,
          sampleAsset: capture.isSample ? capture.assetPath : null,
          redactionState: capture.redactionState.name,
          note: capture.note,
        ),
    ],
    selectedComponentId: session.selectedComponentId,
    conversation: [
      for (final turn in session.conversation)
        api.InspectionTurn(
          turnId: turn.id,
          role: turn.role.name,
          text: turn.text,
          status: turn.status.name,
          createdAt: turn.createdAt,
          componentId: turn.componentId,
          evidenceIds: turn.evidenceIds,
          isSample: turn.isSample,
        ),
    ],
    evidence: [
      for (final item in session.evidence)
        api.InspectionEvidence(
          evidenceId: item.id,
          kind: item.kind.name,
          summary: item.summary,
          createdAt: item.createdAt,
          sourceId: item.sourceId,
          captureId: item.captureId,
          componentId: item.componentId,
          limitations: item.limitations,
          isSample: item.isSample,
        ),
    ],
    measurements: [
      for (final reading in session.measurements)
        api.InspectionMeasurement(
          measurementId: reading.id,
          quantity: reading.quantity,
          value: reading.value,
          unit: reading.unit,
          origin: reading.origin.name,
          recordedAt: reading.recordedAt,
          componentId: reading.componentId,
          conditions: reading.conditions,
          instrumentName: reading.instrumentName,
        ),
    ],
    activeGuideId: session.activeGuideId,
    guideStepIndex: session.guideStepIndex,
    isReferenceOnly: session.isReferenceOnly,
    isSample: session.isSample,
  );
}

InspectionSession decodeInspection(api.InspectionEntry entry) {
  final data = entry.content;
  final match = data.match;
  return InspectionSession(
    id: entry.sessionKey,
    title: data.title,
    createdAt: entry.createdAt,
    updatedAt: entry.updatedAt,
    saveState: SaveState.savedToAccount,
    serverVersion: entry.version,
    referenceId: data.referenceId,
    revisionStatus: RevisionStatus.values.byName(data.revisionStatus),
    match: match == null
        ? null
        : MatchCandidate(
            referenceId: match.referenceId,
            basis: MatchBasis.values.byName(match.basis),
            confidence: match.confidence,
            observedEvidenceIds: match.observedEvidenceIds,
            revisionStatus: RevisionStatus.values.byName(match.revisionStatus),
            limitations: match.limitations,
          ),
    captures: [
      for (final capture in data.captures)
        CaptureRecord(
          id: capture.captureId,
          sessionId: entry.sessionKey,
          origin: CaptureOrigin.values.byName(capture.origin),
          capturedAt: capture.capturedAt,
          assetPath: capture.sampleAsset,
          redactionState: RedactionState.values.byName(capture.redactionState),
          note: capture.note,
        ),
    ],
    selectedComponentId: data.selectedComponentId,
    conversation: [
      for (final turn in data.conversation)
        ConversationTurn(
          id: turn.turnId,
          sessionId: entry.sessionKey,
          role: TurnRole.values.byName(turn.role),
          text: turn.text,
          status: TurnStatus.values.byName(turn.status),
          createdAt: turn.createdAt,
          componentId: turn.componentId,
          evidenceIds: turn.evidenceIds,
          isSample: turn.isSample,
        ),
    ],
    evidence: [
      for (final item in data.evidence)
        EvidenceItem(
          id: item.evidenceId,
          sessionId: entry.sessionKey,
          kind: EvidenceKind.values.byName(item.kind),
          summary: item.summary,
          createdAt: item.createdAt,
          sourceId: item.sourceId,
          captureId: item.captureId,
          componentId: item.componentId,
          limitations: item.limitations,
          isSample: item.isSample,
        ),
    ],
    measurements: [
      for (final reading in data.measurements)
        Measurement(
          id: reading.measurementId,
          quantity: reading.quantity,
          value: reading.value,
          unit: reading.unit,
          origin: MeasurementOrigin.values.byName(reading.origin),
          recordedAt: reading.recordedAt,
          componentId: reading.componentId,
          conditions: reading.conditions,
          instrumentName: reading.instrumentName,
        ),
    ],
    activeGuideId: data.activeGuideId,
    guideStepIndex: data.guideStepIndex,
    isReferenceOnly: data.isReferenceOnly,
    isSample: data.isSample,
  );
}
