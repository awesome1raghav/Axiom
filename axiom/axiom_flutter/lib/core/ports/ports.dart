import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show Widget;

import '../domain/domain.dart';

/// Why something could not be done.
///
/// The interface shows [message] verbatim, so each one is written for the
/// person who will read it, not for a log file.
@immutable
class AxiomFailure implements Exception {
  const AxiomFailure(this.message, {this.kind = FailureKind.unexpected});

  final String message;
  final FailureKind kind;

  @override
  String toString() => 'AxiomFailure(${kind.name}): $message';
}

enum FailureKind {
  /// The capability does not exist in this build.
  notBuilt,

  /// It exists, but the person has not granted what it needs.
  permission,

  /// It exists and is permitted, but cannot reach what it needs right now.
  offline,

  /// The thing asked for is not there.
  notFound,

  /// The request was not valid.
  invalid,
  unexpected,
}

/// Reading the catalogue of known objects.
///
/// Read-only by design: nothing in the app invents a reference, and the
/// catalogue is the same for everyone who has the same build.
abstract interface class ReferenceRepository {
  Future<List<ObjectReference>> listReferences({
    String? query,
    String? category,
  });

  Future<ObjectReference> reference(String id);

  Future<List<ComponentRef>> components(String referenceId);

  Future<List<SourceReference>> sources(List<String> ids);

  Future<List<Guide>> guides(String referenceId);

  Future<List<String>> categories();
}

/// The person's own work.
abstract interface class SessionRepository {
  /// Newest first. Emits again whenever anything in the list changes.
  Stream<List<InspectionSession>> watchSessions();

  Future<List<InspectionSession>> listSessions();

  Future<InspectionSession> session(String id);

  Future<InspectionSession> createSession({
    String? referenceId,
    String? title,
    bool isReferenceOnly = false,
    InspectionSession Function(InspectionSession draft)? prepare,
  });

  /// Returns what was actually stored, including the resulting [SaveState] —
  /// which may be [SaveState.memoryOnly] when there is nowhere to persist to.
  Future<InspectionSession> save(InspectionSession session);

  Future<void> delete(String id);
}

/// Answering a question about an object.
///
/// Implementations never fabricate. One that has no service behind it
/// returns a turn with [TurnStatus.unavailable] rather than a guess.
abstract interface class AnswerRepository {
  CapabilityState get state;

  Future<ConversationTurn> ask({
    required InspectionSession session,
    required String question,
    String? componentId,
  });
}

/// The camera. Implemented in Checkpoint B.
abstract interface class CapturePort {
  CapabilityState get state;

  /// Asks the operating system. Returns the state afterwards.
  Future<CapabilityState> requestPermission();

  Future<CaptureRecord> capture({required String sessionId});
}

abstract interface class LiveCapturePort implements CapturePort {
  Widget preview();

  Future<void> close();
}

/// Loading and rendering a reference's 3D asset. Implemented in Checkpoint C.
abstract interface class SpatialModelPort {
  CapabilityState get state;

  /// Reports what the asset can actually do on this device, without
  /// pretending a missing file is a loading one.
  Future<AssetState> prepare(ObjectReference reference);
}

/// Putting a session anywhere but this device. Implemented in Checkpoint D.
abstract interface class SyncPort {
  CapabilityState get state;

  Future<ShareState> describe(String sessionId);
}
