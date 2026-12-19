import 'package:flutter/foundation.dart';

enum DiagnosisReviewState {
  /// Nothing has been proposed.
  idle('Not started'),

  /// Symptoms gathered, nothing concluded.
  gathering('Gathering observations'),

  /// Possibilities listed, none chosen. This is as far as the app goes
  /// on its own.
  proposed('Possibilities only'),

  /// A person decided which one it was.
  confirmedByPerson('Confirmed by you'),

  /// Reviewed by someone qualified, outside the app.
  reviewed('Expert reviewed');

  const DiagnosisReviewState(this.label);

  final String label;
}

/// Something the person observed, in their own words.
@immutable
class Symptom {
  const Symptom({
    required this.id,
    required this.description,
    required this.recordedAt,
    this.componentId,
    this.captureId,
  });

  final String id;
  final String description;
  final DateTime recordedAt;
  final String? componentId;
  final String? captureId;
}

/// A possibility, never a verdict.
@immutable
class DiagnosisCandidate {
  const DiagnosisCandidate({
    required this.id,
    required this.hypothesis,
    required this.reasoning,
    this.componentId,
    this.supportingEvidenceIds = const [],
    this.contradictingEvidenceIds = const [],
    this.checkToPerform,
    this.safetyNote,
  });

  final String id;
  final String hypothesis;

  /// Why it is on the list. Shown in full, not summarised into confidence.
  final String reasoning;
  final String? componentId;
  final List<String> supportingEvidenceIds;
  final List<String> contradictingEvidenceIds;

  /// What the person can do to rule it in or out themselves.
  final String? checkToPerform;
  final String? safetyNote;
}

@immutable
class DiagnosisState {
  const DiagnosisState({
    this.reviewState = DiagnosisReviewState.idle,
    this.symptoms = const [],
    this.candidates = const [],
    this.confirmedCandidateId,
    this.limitations,
  });

  final DiagnosisReviewState reviewState;
  final List<Symptom> symptoms;
  final List<DiagnosisCandidate> candidates;
  final String? confirmedCandidateId;
  final String? limitations;
}

enum Connectivity { online, offline, unknown }

enum AccessScope {
  /// Nobody else. The only honest value until sharing exists.
  justYou('Only you'),
  namedPeople('Specific people'),
  team('Your team');

  const AccessScope(this.label);

  final String label;
}

enum SyncStatus {
  /// On this device, nowhere else. Not a failure.
  localOnly('On this device only'),
  queued('Waiting to sync'),
  syncing('Syncing'),
  synced('Synced'),
  failed('Sync failed');

  const SyncStatus(this.label);

  final String label;
}

/// Who can reach a session and whether it has left the device.
///
/// Defaults are deliberately the most private and the least optimistic: a
/// session is on this device only, visible to nobody, until something real
/// changes that.
@immutable
class ShareState {
  const ShareState({
    this.scope = AccessScope.justYou,
    this.syncStatus = SyncStatus.localOnly,
    this.connectivity = Connectivity.unknown,
    this.participantCount = 0,
    this.lastSyncedAt,
    this.message,
  });

  final AccessScope scope;
  final SyncStatus syncStatus;
  final Connectivity connectivity;
  final int participantCount;
  final DateTime? lastSyncedAt;
  final String? message;

  bool get hasLeftDevice => syncStatus == SyncStatus.synced;
}
