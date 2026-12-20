import 'package:flutter/widgets.dart';
import '../../core/answers/answer_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/routes.dart';
import '../../app/tokens.dart';
import '../../core/domain/domain.dart';
import '../../core/providers.dart';
import '../../core/ports/ports.dart';
import '../../shared/failure_text.dart';
import '../../shared/widgets/actions.dart';
import '../../shared/widgets/axiom_icons.dart';
import '../../shared/widgets/axiom_scaffold.dart';
import '../../shared/widgets/capture.dart';
import '../../shared/widgets/cards.dart';
import '../../shared/widgets/evidence.dart';
import '../../shared/widgets/fields.dart';
import '../../shared/widgets/sheets.dart';
import '../../shared/widgets/states.dart';
import 'ask_composer.dart';
import 'dictation_sheet.dart';
import 'session_voice_bar.dart';
import 'spatial_model_panel.dart';
import 'workspace_sheets.dart';

/// F05 — the object workspace.
///
/// One session, three ways of looking at it, and a question bar that is
/// always within reach. The selected component and the conversation survive
/// every view switch, because they belong to the session rather than to the
/// view that happens to be on screen.
class WorkspacePage extends ConsumerStatefulWidget {
  const WorkspacePage({super.key, required this.sessionId});

  final String sessionId;

  @override
  ConsumerState<WorkspacePage> createState() => _WorkspacePageState();
}

class _WorkspacePageState extends ConsumerState<WorkspacePage> {
  final TextEditingController _ask = TextEditingController();
  ViewMode _mode = ViewMode.live;
  String? _selectedComponentId;
  bool _selectionModified = false;
  EvidenceKind? _evidenceFilter;
  bool _asking = false;
  bool _recording = false;
  bool _noticeIsError = false;
  String? _observationDraft;
  String? _notice;

  @override
  void dispose() {
    _ask.dispose();
    super.dispose();
  }

  void selectMode(ViewMode mode) => setState(() => _mode = mode);

  /// Tapping the selected part again clears the selection.
  void toggleComponent(String id) => setState(() {
    _selectionModified = true;
    _selectedComponentId = _selectedComponentId == id ? null : id;
  });

  /// Voice "show the connector": select the part and show it in 3D.
  void showPart(ComponentRef part) => setState(() {
    _selectionModified = true;
    _selectedComponentId = part.id;
    _mode = ViewMode.spatial;
  });

  void setEvidenceFilter(EvidenceKind? kind) =>
      setState(() => _evidenceFilter = kind);

  void prefillAsk(ComponentRef component) => setState(() {
    _selectionModified = true;
    _selectedComponentId = component.id;
    _ask.text = 'What does the ${component.name} do?';
  });

  Future<void> _dictate() async {
    if (_asking || _recording) return;
    final adapter = ref.read(dictationProvider);
    final text = await Navigator.of(context).push<String>(
      PageRouteBuilder<String>(
        opaque: false,
        barrierDismissible: true,
        barrierColor: const Color(0x66101216),
        barrierLabel: 'Close dictation',
        pageBuilder: (context, _, _) => Align(
          alignment: Alignment.bottomCenter,
          child: DictationSheet(dictation: adapter),
        ),
      ),
    );
    if (!mounted || text == null) return;
    final draft = _ask.text.trimRight();
    final combined = draft.isEmpty ? text : '$draft $text';
    _ask.value = TextEditingValue(
      text: combined,
      selection: TextSelection.collapsed(offset: combined.length),
    );
  }

  Future<void> _send(InspectionSession session, String question) async {
    if (_asking || _recording) return;
    final repository = ref.read(sessionRepositoryProvider);
    final answers = ref.read(answerRepositoryProvider);
    final componentId = _selectedComponentId;
    setState(() {
      _asking = true;
      _notice = null;
    });

    final now = DateTime.now();
    final asked = ConversationTurn(
      id: 'turn-${now.microsecondsSinceEpoch}',
      sessionId: session.id,
      role: TurnRole.person,
      text: question,
      status: TurnStatus.answered,
      componentId: componentId,
      createdAt: now,
    );
    var questionSaved = false;
    try {
      final current = await repository.save(
        session.copyWith(
          selectedComponentId: componentId,
          clearSelectedComponent: componentId == null,
          conversation: [...session.conversation, asked],
        ),
      );
      questionSaved = true;
      if (mounted && _ask.text.trim() == question) _ask.clear();
      final photoSent =
          await latestPhoto(current, ref.read(photoCacheProvider)) != null;
      final answer = await answers.ask(
        session: current,
        question: question,
        componentId: componentId,
      );
      // A generated answer enters the record as inference, never as fact:
      // it is reasoning over the context, not a source of its own.
      final generated =
          answer.status == TurnStatus.generated ||
          answer.status == TurnStatus.uncertain;
      await repository.save(
        current.copyWith(
          conversation: [...current.conversation, answer],
          evidence: generated
              ? [
                  ...current.evidence,
                  EvidenceItem(
                    id: 'ev-${DateTime.now().microsecondsSinceEpoch}',
                    sessionId: current.id,
                    kind: EvidenceKind.inferred,
                    summary: answer.text,
                    componentId: componentId,
                    createdAt: DateTime.now(),
                    limitations: photoSent
                        ? 'Written by a language model from this session, '
                              'its reference and the latest photo. No source '
                              'confirms it.'
                        : 'Written by a language model from this session and '
                              'its reference. Nothing looked at the object, '
                              'and no source confirms it.',
                  ),
                ]
              : current.evidence,
        ),
      );
      if (mounted) setState(() => _mode = ViewMode.chat);
    } catch (error) {
      if (!mounted) return;
      ref.invalidate(sessionProvider(session.id));
      setState(() {
        _noticeIsError = true;
        _notice = questionSaved
            ? 'Your question was saved. ${messageFor(error)}'
            : messageFor(error);
        if (questionSaved) _mode = ViewMode.chat;
      });
    } finally {
      if (mounted) setState(() => _asking = false);
    }
  }

  Future<void> _addObservation(
    InspectionSession session,
    String? componentName,
  ) async {
    if (_asking || _recording) return;
    final repository = ref.read(sessionRepositoryProvider);
    final componentId = _selectedComponentId;
    setState(() => _recording = true);
    try {
      final text = await Navigator.of(context).push<String>(
        PageRouteBuilder<String>(
          opaque: false,
          barrierDismissible: true,
          barrierColor: const Color(0x66101216),
          barrierLabel: 'Dismiss',
          transitionDuration: AxiomMotion.state,
          pageBuilder: (context, _, _) => Align(
            alignment: Alignment.bottomCenter,
            child: AddObservationSheet(
              componentName: componentName,
              initialText: _observationDraft,
            ),
          ),
        ),
      );
      if (text == null || text.isEmpty || !mounted) return;
      _observationDraft = text;
      final current = await repository.session(session.id);
      final now = DateTime.now();
      await repository.save(
        current.copyWith(
          selectedComponentId: componentId,
          clearSelectedComponent: componentId == null,
          evidence: [
            ...current.evidence,
            EvidenceItem(
              id: 'ev-${now.microsecondsSinceEpoch}',
              sessionId: session.id,
              kind: EvidenceKind.userConfirmed,
              summary: text,
              componentId: componentId,
              createdAt: now,
            ),
          ],
        ),
      );
      if (!mounted) return;
      setState(() {
        _observationDraft = null;
        _noticeIsError = false;
        _mode = ViewMode.evidence;
        _notice = 'Observation recorded.';
      });
    } catch (error) {
      if (!mounted) return;
      ref.invalidate(sessionProvider(session.id));
      setState(() {
        _noticeIsError = true;
        _notice = messageFor(error);
      });
    } finally {
      if (mounted) setState(() => _recording = false);
    }
  }

  void _openTools(InspectionSession session, bool hasModel) {
    showAxiomSheet(
      context,
      ObjectToolsSheet(
        entries: [
          ToolEntry(
            label: 'Share',
            description: 'See what can and cannot leave this device.',
            glyph: AxiomGlyph.share,
            onTap: () => Navigator.of(
              context,
            ).pushNamed(AxiomRoutes.sessionShare(session.id)),
          ),
          ToolEntry(
            label: 'Add an observation',
            description: 'Record something you can see, in your own words.',
            glyph: AxiomGlyph.plus,
            onTap: () => _addObservation(session, null),
          ),
          const ToolEntry(
            label: 'Guided task',
            description:
                'Needs an approved procedure for this object. None is '
                'bundled in this build.',
            glyph: AxiomGlyph.sessions,
          ),
          const ToolEntry(
            label: 'Diagnose',
            description:
                'Needs an answer service to propose causes. None is '
                'connected.',
            glyph: AxiomGlyph.warning,
          ),
          const ToolEntry(
            label: 'Compare',
            description: 'Needs two captures of the same object to compare.',
            glyph: AxiomGlyph.layers,
          ),
          const ToolEntry(
            label: 'Add a measurement',
            description:
                'Arrives with the measurement workflow. Nothing here can '
                'measure from a photograph.',
            glyph: AxiomGlyph.cube,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider(widget.sessionId));
    if (!_selectionModified && session.hasValue && !session.isLoading) {
      _selectedComponentId = session.value?.selectedComponentId;
    }

    return switch (session) {
      AsyncError(:final error) => AxiomScaffold(
        topBar: AxiomTopBar(
          title: 'Session',
          onBack: () =>
              Navigator.of(context).pushReplacementNamed(AxiomRoutes.sessions),
        ),
        body: EmptyState(
          title: error is AxiomFailure && error.kind == FailureKind.notFound
              ? ref.watch(inspectionAccountProvider) == null
                    ? 'Session unavailable while signed out'
                    : 'Session not found'
              : 'Session unavailable',
          body: error is AxiomFailure && error.kind == FailureKind.notFound
              ? 'This session may belong to another account or may have been '
                    'removed. Temporary sessions do not survive closing the app.'
              : messageFor(error),
          actionLabel: 'Back to sessions',
          onAction: () =>
              Navigator.of(context).pushReplacementNamed(AxiomRoutes.sessions),
          secondaryLabel: ref.watch(inspectionAccountProvider) == null
              ? 'Sign in'
              : 'Try again',
          onSecondary: () {
            if (ref.read(inspectionAccountProvider) == null) {
              Navigator.of(context).pushNamed(AxiomRoutes.settings);
            } else {
              ref.invalidate(sessionProvider(widget.sessionId));
            }
          },
        ),
      ),
      AsyncLoading() => const AxiomScaffold(
        topBar: AxiomTopBar(title: 'Session'),
        body: LoadingState(label: 'Opening the session'),
      ),
      AsyncValue(:final value?) => _Workspace(
        state: this,
        session: value,
      ),
    };
  }
}

class _Workspace extends ConsumerWidget {
  const _Workspace({required this.state, required this.session});

  final _WorkspacePageState state;
  final InspectionSession session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.ax.colors;
    final t = context.ax.text;
    final capabilities = ref.watch(capabilitiesProvider);
    final detail = session.referenceId == null
        ? null
        : ref.watch(referenceDetailProvider(session.referenceId!));

    final components = detail?.value?.components ?? const <ComponentRef>[];
    final sources = detail?.value?.sources ?? const <SourceReference>[];
    final selected = components
        .where((x) => x.id == state._selectedComponentId)
        .firstOrNull;
    final hasModel = detail?.value?.reference.availability.hasModel ?? false;

    return AxiomScaffold(
      topBar: AxiomTopBar(
        eyebrow: session.isIdentified
            ? 'Reference selected · ${session.revisionStatus.label}'
            : session.approvedWebReference != null
            ? 'Web reference selected · exact model unverified'
            : 'No reference · ${session.revisionStatus.label}',
        title: session.title,
        onBack: () => Navigator.of(context).maybePop(),
        actions: [
          IconControl(
            glyph: AxiomGlyph.layers,
            semanticLabel: 'Tools',
            onPressed: () => state._openTools(session, hasModel),
          ),
        ],
      ),
      body: Column(
        children: [
          _ModeSwitch(
            mode: state._mode,
            onSelect: state.selectMode,
          ),
          if (session.isIdentified)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AxiomSpace.lg,
                AxiomSpace.sm,
                AxiomSpace.lg,
                0,
              ),
              child: SessionVoiceBar(
                parts: components,
                sources: sources,
                selectedId: state._selectedComponentId,
                onShowPart: state.showPart,
              ),
            ),
          if (state._notice != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AxiomSpace.lg,
                AxiomSpace.md,
                AxiomSpace.lg,
                0,
              ),
              child: StatusBanner(
                message: state._notice!,
                tone: state._noticeIsError
                    ? BannerTone.caution
                    : BannerTone.accent,
              ),
            ),
          Expanded(
            child: switch (state._mode) {
              ViewMode.chat => _ChatView(
                session: session,
                asking: state._asking,
                photo: _photoNote(ref, session),
                onSuggest: (question) => state._send(session, question),
              ),
              ViewMode.live => _LiveView(
                session: session,
                cameraState: capabilities.camera,
              ),
              ViewMode.spatial => _SpatialView(
                session: session,
                components: components,
                selectedId: state._selectedComponentId,
                hasModel: hasModel,
                modelAsset: detail?.value?.reference.modelAsset,
                loading: detail?.isLoading ?? false,
                onSelect: state.toggleComponent,
                onOpenPart: (component) => showAxiomSheet(
                  context,
                  PartDetailSheet(
                    component: component,
                    components: components,
                    sources: sources,
                    revisionStatus: session.revisionStatus,
                    onAsk: () => state.prefillAsk(component),
                  ),
                ),
              ),
              ViewMode.evidence => _EvidenceView(
                session: session,
                components: components,
                sources: sources,
                filter: state._evidenceFilter,
                onFilter: state.setEvidenceFilter,
                onAdd: () => state._addObservation(session, selected?.name),
                onRetry:
                    !state._asking &&
                        session.conversation.lastOrNull?.status ==
                            TurnStatus.failed &&
                        session.conversation.any((t) => t.isFromPerson)
                    ? () => state._send(
                        session,
                        session.conversation
                            .where((t) => t.isFromPerson)
                            .last
                            .text,
                      )
                    : null,
              ),
            },
          ),
          AskComposer(
            controller: state._ask,
            busy:
                state._asking ||
                state._recording ||
                ref.watch(answerServiceProvider).loading,
            voiceState: capabilities.voice,
            contextLabel: selected?.name,
            onVoice: state._dictate,
            onSend: (question) => state._send(session, question),
          ),
        ],
      ),
      bottomBar:
          session.saveState == SaveState.memoryOnly ||
              session.saveState == SaveState.savedToAccount
          ? Container(
              width: double.infinity,
              color: c.surfaceRaised,
              padding: const EdgeInsets.symmetric(
                horizontal: AxiomSpace.lg,
                vertical: AxiomSpace.sm,
              ),
              child: Text(
                session.saveState.label.toUpperCase(),
                style: t.label,
                textAlign: TextAlign.center,
              ),
            )
          : null,
    );
  }
}

class _ModeSwitch extends StatelessWidget {
  const _ModeSwitch({required this.mode, required this.onSelect});

  final ViewMode mode;
  final ValueChanged<ViewMode> onSelect;

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    final t = context.ax.text;

    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.lineSoft)),
      ),
      child: Row(
        children: [
          for (final value in ViewMode.values)
            Expanded(
              child: GestureDetector(
                onTap: () => onSelect(value),
                behavior: HitTestBehavior.opaque,
                child: Semantics(
                  button: true,
                  selected: value == mode,
                  child: AnimatedContainer(
                    duration: AxiomMotion.feedback,
                    curve: AxiomMotion.standard,
                    constraints: const BoxConstraints(minHeight: 46),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: value == mode
                              ? c.accent
                              : const Color(0x00000000),
                          width: 2,
                        ),
                      ),
                    ),
                    child: Text(
                      value.label,
                      style: t.action.copyWith(
                        color: value == mode ? c.ink : c.inkMuted,
                        fontWeight: value == mode
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _LiveView extends StatelessWidget {
  const _LiveView({required this.session, required this.cameraState});

  final InspectionSession session;
  final CapabilityState cameraState;

  @override
  Widget build(BuildContext context) {
    final t = context.ax.text;
    final gutter = AxiomSpace.readableInset(MediaQuery.sizeOf(context).width);
    final capture = session.captures.isEmpty ? null : session.captures.last;
    final hasCamera =
        cameraState == CapabilityState.needsPermission || cameraState.isUsable;
    void openCamera() => Navigator.of(context).pushNamed(
      AxiomRoutes.scan,
      arguments: session.id,
    );

    if (capture == null) {
      return EmptyState(
        glyph: AxiomGlyph.camera,
        title: 'Nothing captured yet',
        body: 'Capture another view to add it to this session.',
        actionLabel: 'Open the camera',
        onAction: openCamera,
      );
    }

    return ListView(
      padding: EdgeInsets.fromLTRB(gutter, AxiomSpace.lg, gutter, gutter),
      children: [
        CapturePreview(capture: capture, aspectRatio: 4 / 3, onDark: false),
        const SizedBox(height: AxiomSpace.lg),
        StatusBanner(
          title: hasCamera ? 'Most recent capture' : 'No live camera',
          tone: BannerTone.neutral,
          message: hasCamera
              ? 'Open the camera to add a new view to this session.'
              : 'This build has no camera, so the most recent capture stands '
                    'in for the live view.',
        ),
        const SizedBox(height: AxiomSpace.lg),
        SecondaryAction(
          label: 'Capture a new view',
          glyph: AxiomGlyph.camera,
          expand: true,
          onPressed: openCamera,
        ),
        const SizedBox(height: AxiomSpace.lg),
        Text(
          '${session.captures.length} capture(s) in this session.',
          style: t.bodySmall,
        ),
      ],
    );
  }
}

/// The 3D mode.
///
/// With no renderable asset this is a labelled reference list, not a
/// pretend viewer: the plan's rule is that an unavailable model says so and
/// never calls itself interactive 3D.
class _SpatialView extends StatelessWidget {
  const _SpatialView({
    required this.session,
    required this.components,
    required this.selectedId,
    required this.hasModel,
    required this.modelAsset,
    required this.loading,
    required this.onSelect,
    required this.onOpenPart,
  });

  final String? modelAsset;

  final InspectionSession session;
  final List<ComponentRef> components;
  final String? selectedId;
  final bool hasModel;
  final bool loading;
  final ValueChanged<String> onSelect;
  final ValueChanged<ComponentRef> onOpenPart;

  @override
  Widget build(BuildContext context) {
    final t = context.ax.text;
    final gutter = AxiomSpace.readableInset(MediaQuery.sizeOf(context).width);

    if (loading) return const LoadingState(label: 'Reading the reference');

    if (!session.isIdentified) {
      return EmptyState(
        glyph: AxiomGlyph.cube,
        title: session.approvedWebReference != null
            ? 'Web reference has no 3D model'
            : 'No reference chosen',
        body:
            'Documented parts and models require a catalogue reference. '
            'so there is nothing to explore in three dimensions.',
      );
    }

    return ListView(
      padding: EdgeInsets.fromLTRB(gutter, AxiomSpace.lg, gutter, gutter),
      children: [
        if (hasModel && modelAsset != null)
          SpatialModelPanel(
            modelAsset: modelAsset!,
            components: components,
            selectedId: selectedId,
            revisionStatus: session.revisionStatus,
            onTapPart: (part) {
              if (part.id != selectedId) onSelect(part.id);
              onOpenPart(part);
            },
          )
        else
          ModelFallback(available: hasModel),
        const SizedBox(height: AxiomSpace.xl),
        SectionHeader(
          title: 'Documented parts',
          caption: selectedId == null
              ? 'Selecting a part keeps it selected across every view.'
              : null,
        ),
        if (components.isEmpty)
          Text(
            'No parts are documented for this reference.',
            style: t.bodyMuted,
          )
        else
          Container(
            decoration: BoxDecoration(
              borderRadius: AxiomRadius.card,
              border: Border.all(color: context.ax.colors.lineSoft),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (final component in components)
                  ComponentRow(
                    component: component,
                    selected: component.id == selectedId,
                    onTap: () {
                      onSelect(component.id);
                      onOpenPart(component);
                    },
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Says what the 3D surface can actually do.
class ModelFallback extends StatelessWidget {
  const ModelFallback({super.key, required this.available});

  final bool available;

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    final t = context.ax.text;

    return Container(
      padding: const EdgeInsets.all(AxiomSpace.xl),
      decoration: BoxDecoration(
        color: c.surfaceSunken,
        borderRadius: AxiomRadius.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AxiomIcon(
            AxiomGlyph.cube,
            size: 28,
            color: AxiomTokens.dark.colors.inkMuted,
            strokeWidth: 1.4,
          ),
          const SizedBox(height: AxiomSpace.lg),
          Text(
            available ? 'Model ready' : '3D model unavailable',
            style: t.titleLarge.copyWith(color: AxiomTokens.dark.colors.ink),
          ),
          const SizedBox(height: AxiomSpace.sm),
          Text(
            available
                ? 'The reference model is bundled with this build.'
                : 'No 3D asset is bundled for this object, so there is '
                      'nothing to orbit, isolate or explode. The documented '
                      'parts below are the reference, and selecting one '
                      'carries through to Live, Evidence and your questions.',
            style: AxiomTokens.dark.text.bodyMuted,
          ),
        ],
      ),
    );
  }
}

class _EvidenceView extends StatelessWidget {
  const _EvidenceView({
    required this.session,
    required this.components,
    required this.sources,
    required this.filter,
    required this.onFilter,
    required this.onAdd,
    this.onRetry,
  });

  final InspectionSession session;
  final List<ComponentRef> components;
  final List<SourceReference> sources;
  final EvidenceKind? filter;
  final ValueChanged<EvidenceKind?> onFilter;
  final VoidCallback onAdd;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final t = context.ax.text;
    final gutter = AxiomSpace.readableInset(MediaQuery.sizeOf(context).width);
    final items = session.evidence
        .where(
          (e) =>
              filter == null ||
              e.kind == filter ||
              (filter == EvidenceKind.reference &&
                  e.id.startsWith('ev-web-reference-')),
        )
        .toList();
    final turns = session.conversation;

    return ListView(
      padding: EdgeInsets.fromLTRB(gutter, AxiomSpace.lg, gutter, gutter),
      children: [
        AxiomChoiceChips(
          allLabel: 'All',
          options: EvidenceKind.values.map((k) => k.label).toList(),
          selected: filter?.label,
          onSelect: (label) => onFilter(
            label == null
                ? null
                : EvidenceKind.values.firstWhere((k) => k.label == label),
          ),
        ),
        const SizedBox(height: AxiomSpace.xl),
        SectionHeader(
          title: 'Record',
          caption: filter == null
              ? '${items.length} records in this session'
              : '${items.length} matching records',
          trailing: TextAction(label: 'Add', onPressed: onAdd, flushEnd: true),
        ),
        if (items.isEmpty)
          Text(
            filter == null
                ? 'Nothing has been recorded yet. Captures, your own '
                      'observations and anything an answer rests on appear '
                      'here.'
                : 'Nothing of that kind is recorded in this session.',
            style: t.bodyMuted,
          )
        else
          for (final item in items)
            GestureDetector(
              onTap: () => showAxiomSheet(
                context,
                EvidenceDetailSheet(
                  item: item,
                  componentName: components
                      .where((x) => x.id == item.componentId)
                      .map((x) => x.name)
                      .firstOrNull,
                  source:
                      sources.where((s) => s.id == item.sourceId).firstOrNull ??
                      webEvidenceSource(item),
                ),
              ),
              behavior: HitTestBehavior.opaque,
              child: EvidenceRow(
                item: item,
                suppressLimitations:
                    item.kind == EvidenceKind.observed &&
                    session.approvedWebReference != null,
                componentName: components
                    .where((x) => x.id == item.componentId)
                    .map((x) => x.name)
                    .firstOrNull,
              ),
            ),
        const SizedBox(height: AxiomSpace.xxl),
        SectionHeader(
          title: 'Questions',
          trailing: onRetry == null
              ? null
              : TextAction(label: 'Retry last question', onPressed: onRetry),
        ),
        if (turns.isEmpty)
          Text('You have not asked anything yet.', style: t.bodyMuted)
        else
          for (final turn in turns) _Turn(turn: turn),
      ],
    );
  }
}

class _Turn extends StatelessWidget {
  const _Turn({required this.turn});

  final ConversationTurn turn;

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    final t = context.ax.text;
    final mine = turn.isFromPerson;

    return Padding(
      padding: const EdgeInsets.only(bottom: AxiomSpace.md),
      child: Container(
        padding: const EdgeInsets.all(AxiomSpace.md),
        decoration: BoxDecoration(
          color: mine ? c.accentSurface : c.surfaceRaised,
          borderRadius: AxiomRadius.card,
          border: Border.all(color: c.lineSoft),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(mine ? 'YOU' : 'AXIOM', style: t.label),
            const SizedBox(height: AxiomSpace.xs),
            Text(turn.text, style: t.body),
            if (!mine) ...[
              const SizedBox(height: AxiomSpace.sm),
              Text(
                turn.status.label.toUpperCase(),
                style: t.label.copyWith(
                  color: switch (turn.status) {
                    TurnStatus.answered => c.inkMuted,
                    TurnStatus.sample ||
                    TurnStatus.generated ||
                    TurnStatus.uncertain ||
                    TurnStatus.unavailable => c.caution,
                    TurnStatus.failed => c.danger,
                    _ => c.inkMuted,
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Whether the next question will carry a photograph, in words.
({bool sends, String text})? _photoNote(WidgetRef ref, InspectionSession s) {
  final capture = s.captures.lastOrNull;
  if (capture == null) return null;
  final held =
      capture.assetPath != null ||
      ref.watch(photoCacheProvider).read(capture.id) != null;
  final time =
      '${capture.capturedAt.hour.toString().padLeft(2, '0')}:'
      '${capture.capturedAt.minute.toString().padLeft(2, '0')}';
  final hasVision =
      ref.watch(assistGatewayProvider) != null &&
      (ref.watch(answerServiceProvider).credentialFor(AnswerProvider.gemini) !=
              null ||
          ref.watch(inspectionAccountProvider) != null);
  if (held && !hasVision) {
    return (
      sends: false,
      text: 'Photo available · connect Gemini in Settings to ask about it',
    );
  }
  return held
      ? (
          sends: true,
          text: 'Photo from $time will be attached to your Gemini request',
        )
      : (
          sends: false,
          text:
              'The photo from $time is no longer on this device, so answers '
              'use the written record only',
        );
}

/// The conversation as a chat: your questions on the right, AXIOM's
/// answers on the left with how far each can be trusted.
class _ChatView extends StatelessWidget {
  const _ChatView({
    required this.session,
    required this.asking,
    required this.photo,
    required this.onSuggest,
  });

  final InspectionSession session;
  final bool asking;
  final ({bool sends, String text})? photo;
  final ValueChanged<String> onSuggest;

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    final t = context.ax.text;
    final gutter = AxiomSpace.readableInset(MediaQuery.sizeOf(context).width);
    final turns = session.conversation;

    final children = <Widget>[
      if (turns.isEmpty) ...[
        _Bubble(
          mine: false,
          child: Text(
            photo?.sends == true
                ? 'Ask me about this object. I look at your latest photo and '
                      'this session\'s record, and say when they are not '
                      'enough to answer.'
                : 'Ask me about this object. I answer from this session\'s '
                      'record, and say when it is not enough to answer.',
            style: t.body,
          ),
        ),
        const SizedBox(height: AxiomSpace.md),
        Wrap(
          spacing: AxiomSpace.sm,
          runSpacing: AxiomSpace.sm,
          children: [
            for (final q in [
              if (photo?.sends == true) 'What is in this photo?',
              'What should I check first?',
              if (photo?.sends == true) 'Does anything look damaged?',
              'Which parts are in the reference?',
            ])
              _Suggestion(label: q, onTap: asking ? null : () => onSuggest(q)),
          ],
        ),
      ] else
        for (final turn in turns) _ChatTurn(turn: turn),
      if (!asking &&
          turns.lastOrNull?.status == TurnStatus.failed &&
          turns.any((t) => t.isFromPerson))
        SecondaryAction(
          label: 'Retry last question',
          onPressed: () =>
              onSuggest(turns.where((t) => t.isFromPerson).last.text),
        ),
      if (asking) const _Typing(),
    ];

    return Column(
      children: [
        Expanded(
          child: ListView(
            reverse: true,
            padding: EdgeInsets.fromLTRB(
              gutter,
              AxiomSpace.lg,
              gutter,
              AxiomSpace.lg,
            ),
            children: children.reversed.toList(),
          ),
        ),
        if (photo != null)
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: gutter,
              vertical: AxiomSpace.sm,
            ),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: c.lineSoft)),
            ),
            child: Row(
              children: [
                AxiomIcon(
                  AxiomGlyph.camera,
                  size: 16,
                  color: photo!.sends ? c.accent : c.inkFaint,
                ),
                const SizedBox(width: AxiomSpace.sm),
                Expanded(child: Text(photo!.text, style: t.bodySmall)),
              ],
            ),
          ),
      ],
    );
  }
}

class _ChatTurn extends StatelessWidget {
  const _ChatTurn({required this.turn});

  final ConversationTurn turn;

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    final t = context.ax.text;
    final mine = turn.isFromPerson;
    final tone = switch (turn.status) {
      TurnStatus.failed => c.danger,
      TurnStatus.sample ||
      TurnStatus.generated ||
      TurnStatus.uncertain ||
      TurnStatus.unavailable => c.caution,
      _ => c.inkMuted,
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: AxiomSpace.md),
      child: _Bubble(
        mine: mine,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(turn.text, style: t.body.copyWith(color: mine ? c.ink : null)),
            if (!mine) ...[
              const SizedBox(height: AxiomSpace.sm),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: tone,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: AxiomSpace.xs + 2),
                  Flexible(
                    child: Text(
                      turn.status.label.toUpperCase(),
                      style: t.label.copyWith(color: tone),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.mine, required this.child});

  final bool mine;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    final t = context.ax.text;
    final width = MediaQuery.sizeOf(context).width;

    final bubble = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: (width * .82).clamp(0, 560)),
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          AxiomSpace.lg,
          AxiomSpace.md,
          AxiomSpace.lg,
          AxiomSpace.md,
        ),
        decoration: BoxDecoration(
          color: mine ? c.accentSurface : c.surfaceRaised,
          borderRadius: BorderRadius.only(
            topLeft: AxiomRadius.lg,
            topRight: AxiomRadius.lg,
            bottomLeft: mine ? AxiomRadius.lg : AxiomRadius.sm,
            bottomRight: mine ? AxiomRadius.sm : AxiomRadius.lg,
          ),
          border: Border.all(color: mine ? c.accentSurface : c.lineSoft),
        ),
        child: child,
      ),
    );

    return Column(
      crossAxisAlignment: mine
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: AxiomSpace.xs),
          child: Text(mine ? 'YOU' : 'AXIOM', style: t.label),
        ),
        bubble,
      ],
    );
  }
}

class _Suggestion extends StatelessWidget {
  const _Suggestion({required this.label, required this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    final t = context.ax.text;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Semantics(
        button: true,
        child: Container(
          constraints: const BoxConstraints(minHeight: 40),
          padding: const EdgeInsets.symmetric(
            horizontal: AxiomSpace.lg,
            vertical: AxiomSpace.sm,
          ),
          decoration: BoxDecoration(
            borderRadius: AxiomRadius.pill,
            border: Border.all(color: c.line),
          ),
          child: Text(label, style: t.bodySmall.copyWith(color: c.ink)),
        ),
      ),
    );
  }
}

/// Shown while an answer is on its way.
class _Typing extends StatefulWidget {
  const _Typing();

  @override
  State<_Typing> createState() => _TypingState();
}

class _TypingState extends State<_Typing> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat();

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    return Semantics(
      label: 'AXIOM is answering',
      child: _Bubble(
        mine: false,
        child: AnimatedBuilder(
          animation: _pulse,
          builder: (context, _) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < 3; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Opacity(
                    opacity:
                        .3 +
                        .7 * (1 - ((_pulse.value * 3 - i) % 3).clamp(0, 1)),
                    child: Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: c.inkMuted,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
