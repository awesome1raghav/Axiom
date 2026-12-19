import 'dart:async';

import '../domain/domain.dart';
import '../ports/ports.dart';
import 'fixtures.dart';

/// Serves the bundled catalogue.
///
/// There is no network here and no cache: the catalogue is whatever shipped
/// with the build. The small delay is deliberate — it keeps the loading
/// states in the interface on the path that real users will take, instead of
/// letting them rot behind an instant answer.
class PreviewReferenceRepository implements ReferenceRepository {
  PreviewReferenceRepository({
    this.latency = const Duration(milliseconds: 180),
  });

  final Duration latency;

  Future<T> _after<T>(T value) => Future<T>.delayed(latency, () => value);

  @override
  Future<List<ObjectReference>> listReferences({
    String? query,
    String? category,
  }) {
    final needle = query?.trim().toLowerCase();
    final results = AxiomFixtures.references
        .where((reference) {
          if (category != null && reference.category != category) return false;
          if (needle == null || needle.isEmpty) return true;
          return reference.name.toLowerCase().contains(needle) ||
              reference.summary.toLowerCase().contains(needle) ||
              (reference.model?.toLowerCase().contains(needle) ?? false);
        })
        .toList(growable: false);
    return _after(results);
  }

  @override
  Future<ObjectReference> reference(String id) async {
    await Future<void>.delayed(latency);
    final match = AxiomFixtures.references.where((r) => r.id == id);
    if (match.isEmpty) {
      throw const AxiomFailure(
        'That reference is not in this build.',
        kind: FailureKind.notFound,
      );
    }
    return match.first;
  }

  @override
  Future<List<ComponentRef>> components(String referenceId) => _after(
    AxiomFixtures.components
        .where((c) => c.referenceId == referenceId)
        .toList(growable: false),
  );

  @override
  Future<List<SourceReference>> sources(List<String> ids) => _after(
    AxiomFixtures.sources
        .where((s) => ids.contains(s.id))
        .toList(
          growable: false,
        ),
  );

  @override
  Future<List<Guide>> guides(String referenceId) => _after(
    AxiomFixtures.guides
        .where((g) => g.referenceId == referenceId)
        .toList(growable: false),
  );

  @override
  Future<List<String>> categories() => _after(
    (AxiomFixtures.references.map((r) => r.category).toSet().toList()..sort()),
  );
}

/// Keeps sessions in memory for as long as the app is running.
///
/// It reports [SaveState.memoryOnly] on every save, and that is the truth:
/// closing the app loses the work. Nothing here writes to disk or to a
/// server, so nothing here may claim otherwise.
class PreviewSessionRepository implements SessionRepository {
  PreviewSessionRepository({List<InspectionSession>? seed}) {
    _sessions.addAll(seed ?? AxiomFixtures.sessions());
    _emit();
  }

  final List<InspectionSession> _sessions = [];
  final StreamController<List<InspectionSession>> _changes =
      StreamController<List<InspectionSession>>.broadcast();
  int _counter = 0;

  List<InspectionSession> get _ordered {
    final copy = [..._sessions]
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return List.unmodifiable(copy);
  }

  void _emit() => _changes.add(_ordered);

  @override
  Stream<List<InspectionSession>> watchSessions() async* {
    yield _ordered;
    yield* _changes.stream;
  }

  @override
  Future<List<InspectionSession>> listSessions() async => _ordered;

  @override
  Future<InspectionSession> session(String id) async {
    final found = _sessions.where((s) => s.id == id);
    if (found.isEmpty) {
      throw const AxiomFailure(
        'That session is no longer open.',
        kind: FailureKind.notFound,
      );
    }
    return found.first;
  }

  @override
  Future<InspectionSession> createSession({
    String? referenceId,
    String? title,
    bool isReferenceOnly = false,
    InspectionSession Function(InspectionSession draft)? prepare,
  }) async {
    final now = DateTime.now();
    final draft = InspectionSession(
      id: 'ses-local-${++_counter}',
      title: title ?? 'Unidentified object',
      createdAt: now,
      updatedAt: now,
      saveState: SaveState.memoryOnly,
      referenceId: referenceId,
      revisionStatus: referenceId == null
          ? RevisionStatus.unknown
          : RevisionStatus.unconfirmed,
      isReferenceOnly: isReferenceOnly,
    );
    final created = prepare?.call(draft) ?? draft;
    _sessions.add(created);
    _emit();
    return created;
  }

  @override
  Future<InspectionSession> save(InspectionSession session) async {
    final stored = session.copyWith(
      updatedAt: DateTime.now(),
      saveState: SaveState.memoryOnly,
    );
    final index = _sessions.indexWhere((s) => s.id == session.id);
    if (index == -1) {
      _sessions.add(stored);
    } else {
      _sessions[index] = stored;
    }
    _emit();
    return stored;
  }

  @override
  Future<void> delete(String id) async {
    _sessions.removeWhere((s) => s.id == id);
    _emit();
  }

  void dispose() => _changes.close();
}

/// Stands in where no answer service is connected.
///
/// It answers nothing. Every question comes back as
/// [TurnStatus.unavailable] with a plain explanation, which is what the
/// interface must be able to render well before any model is wired up.
class UnavailableAnswerRepository implements AnswerRepository {
  const UnavailableAnswerRepository();

  @override
  CapabilityState get state => CapabilityState.notBuilt;

  @override
  Future<ConversationTurn> ask({
    required InspectionSession session,
    required String question,
    String? componentId,
  }) async {
    return ConversationTurn(
      id: 'turn-${DateTime.now().microsecondsSinceEpoch}',
      sessionId: session.id,
      role: TurnRole.axiom,
      text:
          'No answer service is connected in this build, so this question '
          'has not been answered. It has been kept with the session.',
      status: TurnStatus.unavailable,
      componentId: componentId,
      createdAt: DateTime.now(),
    );
  }
}

/// The camera, before Checkpoint B builds it.
class UnavailableCapturePort implements CapturePort {
  const UnavailableCapturePort();

  @override
  CapabilityState get state => CapabilityState.notBuilt;

  @override
  Future<CapabilityState> requestPermission() async => CapabilityState.notBuilt;

  @override
  Future<CaptureRecord> capture({required String sessionId}) async {
    throw const AxiomFailure(
      'The camera is not built in this version.',
      kind: FailureKind.notBuilt,
    );
  }
}

/// Stands in for the camera so the rest of the journey can be walked.
///
/// It produces a capture with [CaptureOrigin.sample] and **no photograph**:
/// nothing in the build is a picture of a real object, so inventing one
/// would be the first lie in a product whose whole point is provenance.
class SampleCapturePort implements CapturePort {
  const SampleCapturePort();

  @override
  CapabilityState get state => CapabilityState.sample;

  @override
  Future<CapabilityState> requestPermission() async => CapabilityState.sample;

  @override
  Future<CaptureRecord> capture({required String sessionId}) async {
    await Future<void>.delayed(const Duration(milliseconds: 220));
    return CaptureRecord(
      id: 'cap-${DateTime.now().microsecondsSinceEpoch}',
      sessionId: sessionId,
      origin: CaptureOrigin.sample,
      capturedAt: DateTime.now(),
      note: 'Stands in for a photograph. No camera was used.',
    );
  }
}

/// The 3D asset pipeline, before Checkpoint C builds it.
class UnavailableSpatialModelPort implements SpatialModelPort {
  const UnavailableSpatialModelPort();

  @override
  CapabilityState get state => CapabilityState.notBuilt;

  @override
  Future<AssetState> prepare(ObjectReference reference) async =>
      reference.modelAsset == null ? AssetState.absent : AssetState.unsupported;
}

/// Sharing and sync, before Checkpoint D builds it.
class LocalOnlySyncPort implements SyncPort {
  const LocalOnlySyncPort();

  @override
  CapabilityState get state => CapabilityState.notBuilt;

  @override
  Future<ShareState> describe(String sessionId) async => const ShareState(
    message: 'Sessions stay on this device. Nothing is uploaded or shared.',
  );
}
