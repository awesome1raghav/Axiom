import 'package:flutter/foundation.dart';

import 'evidence.dart';

enum CaptureOrigin {
  camera('Camera'),
  gallery('From your photos'),
  sample('Sample image');

  const CaptureOrigin(this.label);

  final String label;
}

enum RedactionState {
  /// No redaction tool has run. The frame is exactly what was captured.
  notApplied('Not redacted'),

  /// Redaction was requested but no implementation is available.
  unavailable('Redaction unavailable'),

  applied('Redacted');

  const RedactionState(this.label);

  final String label;
}

/// A photograph taken or chosen for a session.
///
/// Captures stay on the device. Nothing here implies they were uploaded,
/// analysed or understood.
@immutable
class CaptureRecord {
  const CaptureRecord({
    required this.id,
    required this.sessionId,
    required this.origin,
    required this.capturedAt,
    this.localUri,
    this.assetPath,
    this.redactionState = RedactionState.notApplied,
    this.note,
  });

  final String id;
  final String sessionId;
  final CaptureOrigin origin;
  final DateTime capturedAt;

  /// A file on this device. Never a remote address.
  final String? localUri;

  /// A bundled asset, for sample captures only.
  final String? assetPath;

  final RedactionState redactionState;
  final String? note;

  bool get isSample => origin == CaptureOrigin.sample;
}

enum MatchBasis {
  /// The person picked the reference from the library themselves.
  manualSelection('You chose this reference'),

  /// A development fixture pre-attached to a sample session.
  sampleFixture('Sample pairing'),

  /// A recognizer proposed it. No recognizer exists yet.
  recognizer('Proposed by recognition');

  const MatchBasis(this.label);

  final String label;
}

enum RevisionStatus {
  /// Nobody has checked the revision against the object in front of them.
  unconfirmed('Revision unconfirmed'),
  confirmed('Revision confirmed by you'),
  mismatch('Revision does not match'),
  unknown('Revision unknown');

  const RevisionStatus(this.label);

  final String label;

  /// Internals and procedures are only safe to trust once this is true.
  bool get isTrustworthy => this == RevisionStatus.confirmed;
}

/// A proposed pairing between what is in front of the person and a reference.
///
/// [confidence] is null unless something actually computed one. A null
/// confidence is displayed as unknown, never as 100%.
@immutable
class MatchCandidate {
  const MatchCandidate({
    required this.referenceId,
    required this.basis,
    this.confidence,
    this.observedEvidenceIds = const [],
    this.revisionStatus = RevisionStatus.unconfirmed,
    this.limitations,
  });

  final String referenceId;
  final MatchBasis basis;
  final double? confidence;
  final List<String> observedEvidenceIds;
  final RevisionStatus revisionStatus;
  final String? limitations;
}

enum TurnRole { person, axiom }

enum TurnStatus {
  /// Sent, nothing back yet.
  pending('Working'),

  /// A canned fixture reply, clearly marked in the interface.
  sample('Sample answer'),

  answered('Answered'),

  /// Written by a language model. It is not a source, and this label says
  /// so wherever the turn appears.
  generated('Generated · unverified'),

  /// No answer service is connected. Not an error — a missing capability.
  unavailable('No answer service connected'),

  /// Answered, but the answer itself says it is unsure.
  uncertain('Uncertain'),

  cancelled('Cancelled'),
  failed('Could not answer');

  const TurnStatus(this.label);

  final String label;
}

@immutable
class ConversationTurn {
  const ConversationTurn({
    required this.id,
    required this.sessionId,
    required this.role,
    required this.text,
    required this.status,
    required this.createdAt,
    this.componentId,
    this.evidenceIds = const [],
    this.isSample = false,
  });

  final String id;
  final String sessionId;
  final TurnRole role;
  final String text;
  final TurnStatus status;
  final DateTime createdAt;

  /// What the person was pointing at when they asked.
  final String? componentId;

  /// What the answer rests on. An answer with none shows that it has none.
  final List<String> evidenceIds;
  final bool isSample;

  bool get isFromPerson => role == TurnRole.person;
}

enum SaveState {
  /// Kept in memory for this run of the app only. Lost on restart.
  memoryOnly('This session only'),

  /// Written to this device.
  savedLocally('Saved on this device'),

  savedToAccount('Saved to your account'),

  /// Changed since the last save.
  unsaved('Unsaved changes'),

  /// A save was attempted and did not succeed.
  failed('Not saved');

  const SaveState(this.label);

  final String label;
}

/// Everything known about one object the person is working with.
@immutable
class InspectionSession {
  const InspectionSession({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    required this.saveState,
    this.serverVersion,
    this.referenceId,
    this.match,
    this.revisionStatus = RevisionStatus.unconfirmed,
    this.captures = const [],
    this.selectedComponentId,
    this.conversation = const [],
    this.evidence = const [],
    this.measurements = const [],
    this.activeGuideId,
    this.guideStepIndex,
    this.isReferenceOnly = false,
    this.isSample = false,
  });

  final String id;
  final String title;
  final DateTime createdAt;
  final DateTime updatedAt;
  final SaveState saveState;
  final int? serverVersion;

  /// Null while the object is unidentified. A session is still usable then:
  /// captures and questions are kept, and nothing is guessed.
  final String? referenceId;

  final MatchCandidate? match;
  final RevisionStatus revisionStatus;
  final List<CaptureRecord> captures;
  final String? selectedComponentId;
  final List<ConversationTurn> conversation;
  final List<EvidenceItem> evidence;
  final List<Measurement> measurements;
  final String? activeGuideId;
  final int? guideStepIndex;

  /// Opened from the library without a physical object present.
  final bool isReferenceOnly;
  final bool isSample;

  EvidenceItem? get approvedWebReference => evidence
      .where(
        (item) =>
            item.id.startsWith('ev-web-reference-') &&
            item.kind == EvidenceKind.userConfirmed,
      )
      .firstOrNull;

  bool get isIdentified => referenceId != null;

  InspectionSession copyWith({
    String? title,
    DateTime? updatedAt,
    SaveState? saveState,
    String? referenceId,
    MatchCandidate? match,
    RevisionStatus? revisionStatus,
    List<CaptureRecord>? captures,
    String? selectedComponentId,
    bool clearSelectedComponent = false,
    List<ConversationTurn>? conversation,
    List<EvidenceItem>? evidence,
    List<Measurement>? measurements,
    String? activeGuideId,
    int? guideStepIndex,
  }) {
    return InspectionSession(
      id: id,
      title: title ?? this.title,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      saveState: saveState ?? this.saveState,
      serverVersion: serverVersion,
      referenceId: referenceId ?? this.referenceId,
      match: match ?? this.match,
      revisionStatus: revisionStatus ?? this.revisionStatus,
      captures: captures ?? this.captures,
      selectedComponentId: clearSelectedComponent
          ? null
          : (selectedComponentId ?? this.selectedComponentId),
      conversation: conversation ?? this.conversation,
      evidence: evidence ?? this.evidence,
      measurements: measurements ?? this.measurements,
      activeGuideId: activeGuideId ?? this.activeGuideId,
      guideStepIndex: guideStepIndex ?? this.guideStepIndex,
      isReferenceOnly: isReferenceOnly,
      isSample: isSample,
    );
  }
}
