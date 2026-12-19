import 'dart:async';

import 'package:axiom_client/axiom_client.dart' as api;
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import '../domain/domain.dart';
import '../ports/ports.dart';
import '../preview/preview_repositories.dart';
import 'inspection_mapping.dart';

String? inspectionAccountId(api.Client client) =>
    client.auth.authInfoListenable.value?.authUserId.toString();

class ServerpodSessionRepository implements SessionRepository, SyncPort {
  ServerpodSessionRepository(this.client, this.accountId);

  final api.Client client;
  final String accountId;
  final _changes = StreamController<void>.broadcast();
  bool _disposed = false;

  @override
  CapabilityState get state => CapabilityState.ready;

  void _checkAccount() {
    if (_disposed || inspectionAccountId(client) != accountId) {
      throw const AxiomFailure(
        'Your account changed. Open the session again.',
        kind: FailureKind.permission,
      );
    }
  }

  Future<T> _request<T>(Future<T> Function() run) async {
    _checkAccount();
    try {
      final result = await run().timeout(const Duration(seconds: 12));
      _checkAccount();
      return result;
    } on api.InspectionFailure catch (error) {
      throw switch (error.code) {
        'missing' => const AxiomFailure(
          'This session is no longer available in your account.',
          kind: FailureKind.notFound,
        ),
        'conflict' => const AxiomFailure(
          'This session changed on another device. Reload it before retrying.',
        ),
        'limit' => const AxiomFailure(
          'Your account has 50 sessions. Delete one before starting another.',
          kind: FailureKind.invalid,
        ),
        'tooLarge' => const AxiomFailure(
          'This session is too large to save. Start a new session to continue.',
          kind: FailureKind.invalid,
        ),
        _ => const AxiomFailure(
          'The server could not accept those session details.',
          kind: FailureKind.invalid,
        ),
      };
    } on TimeoutException {
      throw const AxiomFailure(
        'AXIOM could not confirm the request. Check your connection and reload the session.',
        kind: FailureKind.offline,
      );
    } on api.ServerpodClientException catch (error) {
      if (error is api.ServerpodClientUnauthorized ||
          error is api.ServerpodClientForbidden) {
        throw const AxiomFailure(
          'Sign in again to open your account sessions.',
          kind: FailureKind.permission,
        );
      }
      throw const AxiomFailure(
        'AXIOM could not reach your account sessions. Try again in a moment.',
        kind: FailureKind.offline,
      );
    }
  }

  @override
  Stream<List<InspectionSession>> watchSessions() => Stream.multi((stream) {
    var active = true;
    var busy = false;
    var queued = false;
    var reportedError = false;
    List<InspectionSession>? previous;

    Future<void> refresh() async {
      if (!active || _disposed) return;
      if (busy) {
        queued = true;
        return;
      }
      busy = true;
      do {
        queued = false;
        try {
          final next = await listSessions();
          final last = previous;
          if (active &&
              !_disposed &&
              !queued &&
              (last == null ||
                  last.length != next.length ||
                  Iterable<int>.generate(next.length).any(
                    (i) =>
                        last[i].id != next[i].id ||
                        last[i].serverVersion != next[i].serverVersion,
                  ))) {
            previous = next;
            reportedError = false;
            stream.add(next);
          }
        } catch (error, stack) {
          if (active && !_disposed && !queued && !reportedError) {
            previous = null;
            reportedError = true;
            stream.addError(error, stack);
          }
        }
      } while (queued && active && !_disposed);
      busy = false;
    }

    final subscription = _changes.stream.listen(
      (_) => unawaited(refresh()),
      onDone: stream.close,
    );
    final timer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => unawaited(refresh()),
    );
    stream.onCancel = () {
      active = false;
      timer.cancel();
      return subscription.cancel();
    };
    unawaited(refresh());
  });

  @override
  Future<List<InspectionSession>> listSessions() async {
    final response = await _request(client.inspection.list);
    return response.map(decodeInspection).toList(growable: false);
  }

  @override
  Future<InspectionSession> session(String id) async =>
      decodeInspection(await _request(() => client.inspection.read(id)));

  @override
  Future<InspectionSession> createSession({
    String? referenceId,
    String? title,
    bool isReferenceOnly = false,
    InspectionSession Function(InspectionSession draft)? prepare,
  }) async {
    final now = DateTime.now();
    final draft = InspectionSession(
      id: '',
      title: title ?? 'Unidentified object',
      createdAt: now,
      updatedAt: now,
      saveState: SaveState.unsaved,
      referenceId: referenceId,
      revisionStatus: referenceId == null
          ? RevisionStatus.unknown
          : RevisionStatus.unconfirmed,
      isReferenceOnly: isReferenceOnly,
    );
    final content = encodeInspection(prepare?.call(draft) ?? draft);
    final saved = await _request(() => client.inspection.create(content));
    _changes.add(null);
    return decodeInspection(saved);
  }

  @override
  Future<InspectionSession> save(InspectionSession session) async {
    final version = session.serverVersion;
    if (version == null) {
      throw const AxiomFailure('This session does not belong to your account.');
    }
    final saved = await _request(
      () => client.inspection.save(
        session.id,
        version,
        encodeInspection(session),
      ),
    );
    _changes.add(null);
    return decodeInspection(saved);
  }

  @override
  Future<void> delete(String id) async {
    await _request(() => client.inspection.delete(id));
    _changes.add(null);
  }

  Future<api.InspectionAnswer?> lookup(
    String id,
    String question,
    String? component,
  ) => _request(
    () => client.inspection.referenceAnswer(id, question, component),
  );

  @override
  Future<ShareState> describe(String sessionId) async {
    final saved = await session(sessionId);
    return ShareState(
      syncStatus: SyncStatus.synced,
      connectivity: Connectivity.online,
      lastSyncedAt: saved.updatedAt,
      message:
          'Sign in to this account on another device to reopen this session. '
          'Your captures stay on the device where you took them.',
    );
  }

  void dispose() {
    _disposed = true;
    unawaited(_changes.close());
  }
}

class ServerpodAnswerRepository implements AnswerRepository {
  const ServerpodAnswerRepository(this.sessions);

  final ServerpodSessionRepository sessions;

  @override
  CapabilityState get state => CapabilityState.sample;

  @override
  Future<ConversationTurn> ask({
    required InspectionSession session,
    required String question,
    String? componentId,
  }) async {
    final reply = await sessions.lookup(session.id, question, componentId);
    final now = DateTime.now();
    return ConversationTurn(
      id: 'turn-${now.microsecondsSinceEpoch}-reference',
      sessionId: session.id,
      role: TurnRole.axiom,
      text: reply == null
          ? 'The sample catalog has no answer for this question. Your question '
                'is saved with the session.'
          : 'Sample catalog note: ${reply.text}',
      status: reply == null ? TurnStatus.unavailable : TurnStatus.sample,
      createdAt: now,
      componentId: reply?.componentId ?? componentId,
      evidenceIds: [
        if (reply != null)
          for (final item in session.evidence)
            if (item.sourceId != null &&
                reply.sourceIds.contains(item.sourceId))
              item.id,
      ],
      isSample: reply?.isSample ?? false,
    );
  }
}

class ServerpodReferenceRepository implements ReferenceRepository {
  ServerpodReferenceRepository(this.client);

  final api.Client client;
  final _offline = PreviewReferenceRepository();
  Future<api.InspectionCatalog>? _catalog;

  Future<T> _read<T>(
    T Function(api.InspectionCatalog) select,
    Future<T> Function() offline,
  ) async {
    final request = _catalog ??= client.referenceCatalog.read().timeout(
      const Duration(seconds: 4),
    );
    api.InspectionCatalog catalog;
    try {
      catalog = await request;
    } on Exception {
      if (identical(_catalog, request)) _catalog = null;
      return offline();
    }
    return select(catalog);
  }

  ObjectReference _reference(api.CatalogReference entry) => ObjectReference(
    id: entry.id,
    name: entry.name,
    availability: ReferenceAvailability.values.byName(entry.availability),
    summary: entry.summary,
    category: entry.category,
    manufacturer: entry.manufacturer,
    model: entry.model,
    revision: entry.revision,
    previewAsset: entry.previewAsset,
    modelAsset: entry.modelAsset,
    componentIds: entry.componentIds ?? const [],
    sourceIds: entry.sourceIds ?? const [],
    guideIds: entry.guideIds ?? const [],
    isSample: entry.isSample,
  );

  @override
  Future<List<ObjectReference>> listReferences({
    String? query,
    String? category,
  }) {
    final needle = query?.trim().toLowerCase() ?? '';
    return _read(
      (data) => [
        for (final entry in data.references)
          if ((category == null || entry.category == category) &&
              (entry.name.toLowerCase().contains(needle) ||
                  entry.summary.toLowerCase().contains(needle) ||
                  (entry.model?.toLowerCase().contains(needle) ?? false)))
            _reference(entry),
      ],
      () => _offline.listReferences(query: query, category: category),
    );
  }

  @override
  Future<ObjectReference> reference(String id) => _read(
    (data) {
      final entry = data.references.where((item) => item.id == id).firstOrNull;
      if (entry == null) {
        throw const AxiomFailure(
          'That reference is not in this catalog.',
          kind: FailureKind.notFound,
        );
      }
      return _reference(entry);
    },
    () => _offline.reference(id),
  );

  @override
  Future<List<ComponentRef>> components(String referenceId) => _read(
    (data) => [
      for (final entry in data.components)
        if (entry.referenceId == referenceId)
          ComponentRef(
            id: entry.id,
            referenceId: entry.referenceId,
            name: entry.name,
            description: entry.description,
            modelNodeName: entry.modelNodeName,
            relations: [
              for (final link
                  in entry.relations ?? const <api.CatalogRelation>[])
                ComponentRelation(
                  ComponentRelationKind.values.byName(link.kind),
                  link.componentId,
                ),
            ],
            sourceIds: entry.sourceIds ?? const [],
          ),
    ],
    () => _offline.components(referenceId),
  );

  @override
  Future<List<SourceReference>> sources(List<String> ids) => _read(
    (data) => [
      for (final entry in data.sources)
        if (ids.contains(entry.id))
          SourceReference(
            id: entry.id,
            title: entry.title,
            status: SourceStatus.values.byName(entry.status),
            url: entry.url,
            assetPath: entry.assetPath,
            revision: entry.revision,
            license: entry.license,
            isSample: entry.isSample,
          ),
    ],
    () => _offline.sources(ids),
  );

  @override
  Future<List<Guide>> guides(String referenceId) => _read(
    (data) => [
      for (final entry in data.guides)
        if (entry.referenceId == referenceId)
          Guide(
            id: entry.id,
            referenceId: entry.referenceId,
            title: entry.title,
            steps: [
              for (final step in entry.steps)
                GuideStep(
                  id: step.id,
                  instruction: step.instruction,
                  prerequisite: step.prerequisite,
                  componentId: step.componentId,
                  checkpoint: step.checkpoint,
                  limitation: step.limitation,
                ),
            ],
            summary: entry.summary,
            sourceIds: entry.sourceIds ?? const [],
            prerequisites: entry.prerequisites ?? const [],
            isApproved: entry.isApproved,
            isSample: entry.isSample,
          ),
    ],
    () => _offline.guides(referenceId),
  );

  @override
  Future<List<String>> categories() => _read(
    (data) =>
        data.references.map((item) => item.category).toSet().toList()..sort(),
    _offline.categories,
  );
}
