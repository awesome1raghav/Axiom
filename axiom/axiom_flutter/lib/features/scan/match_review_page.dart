import 'package:axiom_client/axiom_client.dart' show VisualMatch;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/routes.dart';
import '../../app/tokens.dart';
import '../../core/domain/domain.dart';
import '../../core/providers.dart';
import '../../shared/failure_text.dart';
import '../../shared/widgets/actions.dart';
import '../../shared/widgets/axiom_scaffold.dart';
import '../../shared/widgets/capture.dart';
import '../../shared/widgets/cards.dart';
import '../../shared/widgets/fields.dart';
import '../../shared/widgets/states.dart';
import 'scan_state.dart';
import 'start_session.dart';
import 'visual_search_panel.dart';

/// F04 — Match review.
///
/// A person's chosen reference stays unconfirmed after visual search.
class MatchReviewPage extends ConsumerStatefulWidget {
  const MatchReviewPage({super.key});

  @override
  ConsumerState<MatchReviewPage> createState() => _MatchReviewPageState();
}

class _MatchReviewPageState extends ConsumerState<MatchReviewPage> {
  String? _selectedId;
  VisualMatch? _selectedWeb;
  bool _working = false;
  String? _saveError;

  Future<void> _confirm({
    ObjectReference? reference,
    VisualMatch? webReference,
  }) async {
    if (_working) return;
    setState(() {
      _working = true;
      _saveError = null;
    });
    final capture = ref.read(scanControllerProvider).capture;
    final String sessionId;
    try {
      sessionId = await startSessionFromScan(
        ref,
        capture: capture,
        reference: reference,
        webReference: webReference,
      );
    } catch (error) {
      if (mounted) {
        setState(() {
          _working = false;
          _saveError = messageFor(error);
        });
      }
      return;
    }
    if (!mounted) return;
    ref.read(scanControllerProvider.notifier).reset(keepPhoto: true);
    Navigator.of(context).pushNamedAndRemoveUntil(
      AxiomRoutes.session(sessionId),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    final t = context.ax.text;
    final capture = ref.watch(scanControllerProvider).capture;
    final photo = capture == null
        ? null
        : ref.watch(photoCacheProvider).read(capture.id);
    final references = ref.watch(referenceListProvider(ReferenceQuery.all));
    final gutter = AxiomSpace.readableInset(MediaQuery.sizeOf(context).width);

    return AxiomScaffold(
      topBar: AxiomTopBar(
        eyebrow: 'Step 2 of 2',
        title: 'Which object is this?',
        onBack: () => Navigator.of(context).maybePop(),
      ),
      bottomBar: switch (references) {
        AsyncValue(value: final value?) => _Dock(
          working: _working,
          canConfirm: _selectedId != null || _selectedWeb != null,
          onConfirm: () => _confirm(
            reference: value.where((r) => r.id == _selectedId).firstOrNull,
            webReference: _selectedWeb,
          ),
          onSkip: () => _confirm(),
          onAnotherAngle: () => Navigator.of(context).popUntil(
            (route) => route.settings.name == AxiomRoutes.scan,
          ),
        ),
        _ => null,
      },
      body: switch (references) {
        AsyncError(:final error) => InlineError(
          message: messageFor(error),
          onRetry: () =>
              ref.invalidate(referenceListProvider(ReferenceQuery.all)),
        ),
        AsyncLoading() => const LoadingState(label: 'Reading the catalogue'),
        AsyncValue(:final value?) => ListView(
          padding: EdgeInsets.fromLTRB(gutter, AxiomSpace.lg, gutter, gutter),
          children: [
            if (_saveError != null) ...[
              StatusBanner(message: _saveError!, tone: BannerTone.caution),
              const SizedBox(height: AxiomSpace.lg),
            ],
            // A thumbnail, not a hero. The decision on this screen is the
            // reference list below, and it has to be visible without
            // scrolling for the screen to make sense.
            if (capture != null) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 92,
                    child: CapturePreview(
                      capture: capture,
                      aspectRatio: 1,
                      onDark: false,
                    ),
                  ),
                  const SizedBox(width: AxiomSpace.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('YOUR CAPTURE', style: t.label),
                        const SizedBox(height: 2),
                        Text(
                          capture.origin.label,
                          style: t.bodySmall.copyWith(color: c.inkMuted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AxiomSpace.lg),
            ],
            StatusBanner(
              title: _selectedWeb == null
                  ? 'Review the reference'
                  : 'Suggested reference · awaiting your approval',
              tone: BannerTone.caution,
              message: _selectedWeb == null
                  ? 'Search your photo to suggest a reference, or choose one below.'
                  : '${_selectedWeb!.title}\nThis is an unverified visual-search match. Approve it to continue, or choose another result.',
            ),
            const SizedBox(height: AxiomSpace.xl),
            if (photo != null) ...[
              VisualSearchPanel(
                key: ValueKey(capture!.id),
                photo: photo,
                selectedUrl: _selectedWeb?.url,
                onSelected: (match) {
                  if (_working) return;
                  setState(() {
                    _selectedWeb = match;
                    _selectedId = null;
                  });
                },
              ),
              const SizedBox(height: AxiomSpace.xl),
            ],
            const SectionHeader(title: 'Choose a reference'),
            for (final reference in value.where(
              (r) => r.availability.canOpenSession,
            )) ...[
              _Candidate(
                reference: reference,
                selected: _selectedId == reference.id,
                onTap: _working
                    ? () {}
                    : () => setState(() {
                        _selectedId = reference.id;
                        _selectedWeb = null;
                      }),
              ),
              const SizedBox(height: AxiomSpace.sm),
            ],
            const SizedBox(height: AxiomSpace.lg),
            if (_selectedId != null)
              Text(
                'Confirming records that you chose this reference. The '
                'physical revision stays unconfirmed until you check it '
                'against the object itself.',
                style: t.bodySmall.copyWith(color: c.caution),
              ),
          ],
        ),
      },
    );
  }
}

class _Candidate extends StatelessWidget {
  const _Candidate({
    required this.reference,
    required this.selected,
    required this.onTap,
  });

  final ObjectReference reference;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    final t = context.ax.text;

    return AxiomCard(
      onTap: onTap,
      semanticLabel: reference.name,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 18,
            height: 18,
            margin: const EdgeInsets.only(top: 2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? c.accent : c.line,
                width: selected ? 6 : 1,
              ),
            ),
          ),
          const SizedBox(width: AxiomSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(reference.name, style: t.titleMedium),
                if (reference.designation.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    reference.designation,
                    style: t.mono.copyWith(color: c.inkMuted),
                  ),
                ],
                const SizedBox(height: AxiomSpace.xs),
                Text(
                  reference.availability.label.toUpperCase(),
                  style: t.label,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The three ways out of this screen, none of them hidden below a scroll.
class _Dock extends StatelessWidget {
  const _Dock({
    required this.working,
    required this.canConfirm,
    required this.onConfirm,
    required this.onSkip,
    required this.onAnotherAngle,
  });

  final bool working;
  final bool canConfirm;
  final VoidCallback onConfirm;
  final VoidCallback onSkip;
  final VoidCallback onAnotherAngle;

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.lineSoft)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AxiomSpace.readableInset(
              MediaQuery.sizeOf(context).width,
            ),
            vertical: AxiomSpace.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // The label carries the reason it is disabled. A separate
              // hint line would make this dock too tall for a short screen
              // and cover the very list it points at.
              PrimaryAction(
                label: switch ((working, canConfirm)) {
                  (true, _) => 'Opening the session',
                  (false, false) => 'Choose a reference first',
                  (false, true) => 'Approve reference and continue',
                },
                expand: true,
                onPressed: canConfirm && !working ? onConfirm : null,
              ),
              const SizedBox(height: AxiomSpace.sm),
              SecondaryAction(
                label: 'Continue without a reference',
                expand: true,
                onPressed: working ? null : onSkip,
              ),
              const SizedBox(height: AxiomSpace.sm),
              TextAction(
                label: 'Scan another angle',
                onPressed: working ? null : onAnotherAngle,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
