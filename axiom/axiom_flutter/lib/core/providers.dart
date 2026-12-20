import 'dart:async';
import 'dart:typed_data';

import 'package:axiom_client/axiom_client.dart' as api;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'answers/answer_service.dart';
import 'voice/session_voice_tools.dart';
import 'workspace/workspace_gateway.dart';
import 'scan/scan_lookup.dart';
import 'answers/server_routes.dart';
import 'domain/domain.dart';
import 'media/device_capture.dart';
import 'media/dictation.dart';
import 'media/photo_cache.dart';
import 'ports/ports.dart';
import 'preview/preview_repositories.dart';
import 'serverpod/inspection_repositories.dart';

/// What this build can actually do.
///
/// Every screen asks this rather than assuming, and every value here is the
/// truth about the code that exists today. Each checkpoint moves exactly the
/// entries it has genuinely implemented.
final capabilitiesProvider = Provider<AppCapabilities>((ref) {
  final signedIn = ref.watch(inspectionAccountProvider) != null;
  return AppCapabilities(
    referenceCatalogue: CapabilityState.sample,
    sessionStorage: signedIn ? CapabilityState.ready : CapabilityState.sample,
    camera: ref.watch(capturePortProvider).state,
    recognition: CapabilityState.notBuilt,
    spatialModel: CapabilityState.notBuilt,
    answers: ref.watch(answerServiceProvider).isConfigured
        ? CapabilityState.ready
        : (signedIn ? CapabilityState.sample : CapabilityState.notBuilt),
    voice: ref.watch(dictationProvider) == null
        ? CapabilityState.notBuilt
        : CapabilityState.needsPermission,
    measurement: CapabilityState.notBuilt,
    cloudSync: signedIn ? CapabilityState.ready : CapabilityState.notBuilt,
    collaboration: CapabilityState.notBuilt,
  );
});

// ---------------------------------------------------------------- settings

class SettingsController extends Notifier<AxiomSettings> {
  @override
  AxiomSettings build() => const AxiomSettings();

  void setReduceMotion(bool value) =>
      state = state.copyWith(reduceMotion: value);

  void setHighContrast(bool value) =>
      state = state.copyWith(highContrast: value);

  void setShowEvidenceBadges(bool value) =>
      state = state.copyWith(showEvidenceBadges: value);

  void setTextScaleBoost(int value) =>
      state = state.copyWith(textScaleBoost: value.clamp(0, 2));
}

/// Preferences for this run. Nothing is persisted yet, and Settings says so.
final settingsProvider = NotifierProvider<SettingsController, AxiomSettings>(
  SettingsController.new,
);

// ------------------------------------------------------------ repositories

final inspectionClientProvider = Provider<api.Client?>((ref) => null);

final assistGatewayProvider = Provider<AssistGateway?>((ref) {
  final client = ref.watch(inspectionClientProvider);
  return client == null ? null : AssistGateway(client);
});

final scanGatewayProvider = Provider<ScanGateway?>((ref) {
  final client = ref.watch(inspectionClientProvider);
  return client == null ? null : ServerpodScanGateway(client);
});

/// One duplicate guard for the whole app run, per account: the same code
/// scanned again, on any screen, is not sent again. Switching accounts
/// starts afresh, so nothing carries over between accounts.
final scanLookupProvider = Provider<ScanLookup>((ref) {
  ref.watch(inspectionAccountProvider);
  final lookup = ScanLookup(
    gateway: () => ref.read(scanGatewayProvider),
    signedIn: () => ref.read(inspectionAccountProvider) != null,
  );
  ref.onDispose(lookup.dispose);
  return lookup;
});

final lotsGatewayProvider = Provider<LotsGateway?>((ref) {
  final client = ref.watch(inspectionClientProvider);
  final account = ref.watch(inspectionAccountProvider);
  return client == null || account == null
      ? null
      : ServerpodLotsGateway(client);
});

final workspaceGatewayProvider = Provider<WorkspaceGateway?>((ref) {
  final client = ref.watch(inspectionClientProvider);
  final account = ref.watch(inspectionAccountProvider);
  return client == null || account == null
      ? null
      : ServerpodWorkspaceGateway(client);
});

/// The workspace new packages go to, per account and app run.
final activeWorkspaceProvider =
    NotifierProvider<ActiveWorkspace, api.WorkspaceSummary?>(
      ActiveWorkspace.new,
    );

class ActiveWorkspace extends Notifier<api.WorkspaceSummary?> {
  @override
  api.WorkspaceSummary? build() {
    ref.watch(inspectionAccountProvider);
    return null;
  }

  void choose(api.WorkspaceSummary? workspace) => state = workspace;
}

final inspectionAccountProvider = NotifierProvider<InspectionAccount, String?>(
  InspectionAccount.new,
);

class InspectionAccount extends Notifier<String?> {
  @override
  String? build() {
    final client = ref.watch(inspectionClientProvider);
    if (client == null) return null;
    final source = client.auth.authInfoListenable;
    void update() => state = inspectionAccountId(client);
    source.addListener(update);
    ref.onDispose(() => source.removeListener(update));
    return inspectionAccountId(client);
  }
}

final referenceRepositoryProvider = Provider<ReferenceRepository>((ref) {
  final client = ref.watch(inspectionClientProvider);
  return client == null
      ? PreviewReferenceRepository()
      : ServerpodReferenceRepository(client);
});

final _previewSessionsProvider = Provider<SessionRepository>((ref) {
  final repository = PreviewSessionRepository();
  ref.onDispose(repository.dispose);
  return repository;
});

final _accountSessionsProvider = Provider<ServerpodSessionRepository?>((ref) {
  final client = ref.watch(inspectionClientProvider);
  final account = ref.watch(inspectionAccountProvider);
  if (client == null || account == null) return null;
  final repository = ServerpodSessionRepository(client, account);
  ref.onDispose(repository.dispose);
  return repository;
});

final sessionRepositoryProvider = Provider<SessionRepository>(
  (ref) =>
      ref.watch(_accountSessionsProvider) ??
      ref.watch(_previewSessionsProvider),
);

final answerRepositoryProvider = Provider<AnswerRepository>((ref) {
  final config = ref.watch(answerServiceProvider);
  final gateway = ref.watch(assistGatewayProvider);
  final signedIn = ref.watch(inspectionAccountProvider) != null;
  final textProvider = config.credentialFor(config.provider) != null
      ? config.provider
      : config.connectedProviders
                .where((p) => p.answersQuestions)
                .firstOrNull ??
            AnswerProvider.gemini;
  final textKey = config.credentialFor(textProvider);
  final photoKey = config.credentialFor(AnswerProvider.gemini);
  if (gateway != null && (textKey != null || photoKey != null || signedIn)) {
    final photos = ref.watch(photoCacheProvider);
    void ready() {
      if (config.loading) {
        throw const AxiomFailure(
          'Wait for saved connections to finish restoring.',
        );
      }
      if (config.loadError case final error?) throw AxiomFailure(error);
    }

    return LlmAnswerRepository(
      references: ref.watch(referenceRepositoryProvider),
      send: (context, question) {
        ready();
        return gateway.answer(textProvider, textKey ?? '', context, question);
      },
      photoFor: (session) => latestPhoto(session, photos),
      sendWithPhoto: (context, question, photo) {
        ready();
        if (photoKey == null && !signedIn) {
          throw const AxiomFailure(
            'Connect Google Gemini in Settings to answer photo questions, or sign in to use the server connection. Your text provider remains available for text.',
          );
        }
        return gateway.answerAboutPhoto(
          AnswerProvider.gemini,
          photoKey ?? '',
          context,
          question,
          photo,
        );
      },
    );
  }
  final repository = ref.watch(_accountSessionsProvider);
  return repository == null
      ? const UnavailableAnswerRepository()
      : ServerpodAnswerRepository(repository);
});

final deviceInputsProvider = Provider<bool>((ref) => false);
final photoCacheProvider = Provider<PhotoCache>((ref) {
  ref.watch(inspectionAccountProvider);
  final photos = PhotoCache();
  ref.onDispose(photos.clear);
  return photos;
});

final capturePortProvider = Provider<CapturePort>((ref) {
  final supported =
      kIsWeb ||
      const {
        TargetPlatform.android,
        TargetPlatform.iOS,
      }.contains(defaultTargetPlatform);
  if (!ref.watch(deviceInputsProvider) || !supported) {
    return const UnavailableCapturePort();
  }
  final port = DeviceCapture(ref.watch(photoCacheProvider));
  ref.onDispose(() => unawaited(port.close()));
  return port;
});

final dictationProvider = Provider<Dictation?>((ref) {
  final supported =
      kIsWeb ||
      const {
        TargetPlatform.android,
        TargetPlatform.iOS,
        TargetPlatform.macOS,
        TargetPlatform.windows,
      }.contains(defaultTargetPlatform);
  if (!ref.watch(deviceInputsProvider) || !supported) return null;
  final dictation = Dictation(SpeechToText());
  ref.onDispose(dictation.dispose);
  return dictation;
});

/// The stand-in used when the real camera is not available, so the capture
/// journey can still be walked end to end and reviewed.
final sampleCapturePortProvider = Provider<CapturePort>(
  (ref) => const SampleCapturePort(),
);

final spatialModelPortProvider = Provider<SpatialModelPort>(
  (ref) => const UnavailableSpatialModelPort(),
);

final syncPortProvider = Provider<SyncPort>(
  (ref) => ref.watch(_accountSessionsProvider) ?? const LocalOnlySyncPort(),
);

// --------------------------------------------------------------- catalogue

/// A library search, as a value so it can key a provider family.
@immutable
class ReferenceQuery {
  const ReferenceQuery({this.text, this.category});

  static const ReferenceQuery all = ReferenceQuery();

  final String? text;
  final String? category;

  ReferenceQuery copyWith({
    String? text,
    String? category,
    bool clearCategory = false,
  }) {
    return ReferenceQuery(
      text: text ?? this.text,
      category: clearCategory ? null : (category ?? this.category),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ReferenceQuery &&
      other.text == text &&
      other.category == category;

  @override
  int get hashCode => Object.hash(text, category);
}

final referenceListProvider =
    FutureProvider.family<List<ObjectReference>, ReferenceQuery>((
      ref,
      query,
    ) {
      return ref
          .watch(referenceRepositoryProvider)
          .listReferences(query: query.text, category: query.category);
    });

final referenceCategoriesProvider = FutureProvider<List<String>>((ref) {
  return ref.watch(referenceRepositoryProvider).categories();
});

/// A reference and everything that belongs to it, fetched together so a
/// detail screen has one loading state instead of four.
@immutable
class ReferenceDetail {
  const ReferenceDetail({
    required this.reference,
    required this.components,
    required this.sources,
    required this.guides,
  });

  final ObjectReference reference;
  final List<ComponentRef> components;
  final List<SourceReference> sources;
  final List<Guide> guides;

  /// Sources the reference names but that are not bundled. Shown as missing
  /// rather than quietly left out of the list.
  List<SourceReference> get missingSources =>
      sources.where((s) => s.status == SourceStatus.missing).toList();
}

final referenceDetailProvider = FutureProvider.family<ReferenceDetail, String>((
  ref,
  id,
) async {
  final repository = ref.watch(referenceRepositoryProvider);
  final reference = await repository.reference(id);
  final results = await Future.wait([
    repository.components(id),
    repository.sources(reference.sourceIds),
    repository.guides(id),
  ]);
  return ReferenceDetail(
    reference: reference,
    components: results[0] as List<ComponentRef>,
    sources: results[1] as List<SourceReference>,
    guides: results[2] as List<Guide>,
  );
});

/// Reference ids to display names, for lists that show both a session and
/// the object it is of without a nested request per row.
final referenceNamesProvider = Provider<Map<String, String>>((ref) {
  final references = ref.watch(referenceListProvider(ReferenceQuery.all));
  return {
    for (final reference in references.value ?? const <ObjectReference>[])
      reference.id: reference.name,
  };
});

// ---------------------------------------------------------------- sessions

final sessionsProvider = StreamProvider<List<InspectionSession>>((ref) {
  return ref.watch(sessionRepositoryProvider).watchSessions();
});

/// What Home shows: the few most recently touched sessions.
final recentSessionsProvider = Provider<AsyncValue<List<InspectionSession>>>((
  ref,
) {
  return ref
      .watch(sessionsProvider)
      .whenData((sessions) => sessions.take(3).toList(growable: false));
});

final sessionProvider = FutureProvider.autoDispose
    .family<InspectionSession, String>((
      ref,
      id,
    ) {
      // Re-reads whenever the list changes, so a detail screen cannot sit on a
      // session that has since been edited or deleted.
      ref.watch(sessionsProvider);
      return ref.watch(sessionRepositoryProvider).session(id);
    }, retry: (_, _) => null);

final sessionSyncProvider = FutureProvider.autoDispose
    .family<ShareState, String>((
      ref,
      id,
    ) async {
      final sync = ref.watch(syncPortProvider);
      await ref.watch(sessionProvider(id).future);
      return sync.describe(id);
    });

/// The newest capture of a session whose pixels this device still holds:
/// a camera photo from this run, or a bundled sample image.
Future<AttachedPhoto?> latestPhoto(
  InspectionSession session,
  PhotoCache photos,
) async {
  final capture = session.captures.lastOrNull;
  if (capture == null) return null;
  Uint8List? bytes = photos.read(capture.id);
  if (bytes == null && capture.assetPath != null) {
    try {
      final data = await rootBundle.load(capture.assetPath!);
      bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    } catch (_) {
      bytes = null;
    }
  }
  if (bytes == null) return null;
  final type = sniffImageType(bytes);
  if (type == null) return null;
  return AttachedPhoto(captureId: capture.id, bytes: bytes, mimeType: type);
}

/// One instance per signed-in account; changing account resets the controller.
final accountConnectionStoreProvider = Provider<ConnectionStore?>((ref) {
  final account = ref.watch(inspectionAccountProvider);
  final gateway = ref.watch(assistGatewayProvider);
  return account == null || gateway == null
      ? null
      : AccountConnectionStore(gateway, account);
});

class AccountConnectionStore implements ConnectionStore {
  AccountConnectionStore(this.gateway, this.account);
  final AssistGateway gateway;
  final String account;
  @override
  Future<SavedConnections> load() => gateway.savedConnections();
  @override
  Future<SavedConnections> save(AnswerProvider provider, String key) =>
      gateway.saveConnection(provider, key);
  @override
  Future<SavedConnections> remove(AnswerProvider provider) =>
      gateway.removeConnection(provider);
  @override
  Future<SavedConnections> select(AnswerProvider provider) =>
      gateway.selectConnection(provider);
}
