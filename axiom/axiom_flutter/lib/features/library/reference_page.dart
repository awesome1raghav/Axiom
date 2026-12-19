import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/routes.dart';
import '../../app/tokens.dart';
import '../../core/domain/domain.dart';
import '../../core/providers.dart';
import '../../shared/failure_text.dart';
import '../../shared/widgets/actions.dart';
import '../../shared/widgets/axiom_scaffold.dart';
import '../../shared/widgets/evidence.dart';
import '../../shared/widgets/cards.dart';
import '../../shared/widgets/fields.dart';
import '../../shared/widgets/states.dart';

/// F08 — Reference detail.
///
/// What is documented about one object: its parts, the sources behind them,
/// and the procedures written for it. Every gap is shown as a gap.
class ReferencePage extends ConsumerStatefulWidget {
  const ReferencePage({super.key, required this.referenceId});

  final String referenceId;

  @override
  ConsumerState<ReferencePage> createState() => _ReferencePageState();
}

class _ReferencePageState extends ConsumerState<ReferencePage> {
  var _opening = false;
  String? _openError;

  Future<void> _openSession(ObjectReference reference) async {
    if (_opening) return;
    setState(() {
      _opening = true;
      _openError = null;
    });
    try {
      final session = await ref
          .read(sessionRepositoryProvider)
          .createSession(
            referenceId: reference.id,
            title: reference.name,
            isReferenceOnly: true,
          );
      if (!mounted) return;
      Navigator.of(context).pushNamed(AxiomRoutes.session(session.id));
    } catch (error) {
      if (!mounted) return;
      setState(() => _openError = messageFor(error));
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final referenceId = widget.referenceId;
    final detail = ref.watch(referenceDetailProvider(referenceId));

    return AxiomScaffold(
      topBar: AxiomTopBar(
        eyebrow: 'Reference',
        title: detail.value?.reference.name ?? 'Reference',
        onBack: () => Navigator.of(context).maybePop(),
      ),
      body: switch (detail) {
        AsyncError(:final error) => InlineError(
          message: messageFor(error),
          onRetry: () => ref.invalidate(referenceDetailProvider(referenceId)),
        ),
        AsyncLoading() => const LoadingState(label: 'Reading the reference'),
        AsyncValue(:final value?) => _Detail(
          detail: value,
          openError: _openError,
          onOpenSession: _opening ? null : () => _openSession(value.reference),
        ),
      },
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({
    required this.detail,
    required this.onOpenSession,
    this.openError,
  });

  final ReferenceDetail detail;
  final VoidCallback? onOpenSession;
  final String? openError;

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    final t = context.ax.text;
    final reference = detail.reference;
    final gutter = AxiomSpace.gutter(MediaQuery.sizeOf(context).width);
    final openable = reference.availability.canOpenSession;

    return ListView(
      padding: EdgeInsets.fromLTRB(gutter, AxiomSpace.lg, gutter, gutter),
      children: [
        if (reference.designation.isNotEmpty)
          Text(
            reference.designation,
            style: t.mono.copyWith(color: c.inkMuted),
          ),
        const SizedBox(height: AxiomSpace.sm),
        Text(reference.summary, style: t.body),
        const SizedBox(height: AxiomSpace.lg),
        StatusBanner(
          title: reference.availability.label,
          tone: openable ? BannerTone.neutral : BannerTone.caution,
          message: switch (reference.availability) {
            ReferenceAvailability.complete =>
              'Imagery, parts and documentation are all bundled with this '
                  'build.',
            ReferenceAvailability.modelUnavailable =>
              'There is no 3D asset for this object, so it cannot be '
                  'explored in three dimensions. The parts below are still '
                  'documented.',
            ReferenceAvailability.sourceMissing =>
              'The documentation behind this entry is not bundled, so its '
                  'claims cannot be traced anywhere.',
            ReferenceAvailability.unavailable =>
              'Nothing is bundled for this entry beyond its name. A session '
                  'cannot be opened from it.',
          },
        ),
        const SizedBox(height: AxiomSpace.lg),
        if (openError != null) ...[
          StatusBanner(message: openError!, tone: BannerTone.caution),
          const SizedBox(height: AxiomSpace.lg),
        ],
        if (openable)
          PrimaryAction(
            label: 'Open a session',
            expand: true,
            onPressed: onOpenSession,
          )
        else
          Text(
            'Opening a session is unavailable for this entry.',
            style: t.bodySmall.copyWith(color: c.caution),
          ),
        const SizedBox(height: AxiomSpace.xxl),

        SectionHeader(
          title: 'Parts',
          caption: detail.components.isEmpty
              ? null
              : '${detail.components.length} documented',
        ),
        if (detail.components.isEmpty)
          Text('No parts are documented for this entry.', style: t.bodyMuted)
        else
          Container(
            decoration: BoxDecoration(
              borderRadius: AxiomRadius.card,
              border: Border.all(color: c.lineSoft),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (final component in detail.components)
                  ComponentRow(component: component),
              ],
            ),
          ),
        const SizedBox(height: AxiomSpace.xxl),

        const SectionHeader(title: 'Sources'),
        if (detail.sources.isEmpty)
          Text(
            'This entry names no sources, so nothing it says can be traced.',
            style: t.bodyMuted,
          )
        else
          Column(
            children: [
              for (final source in detail.sources) ...[
                SourceCard(source: source),
                const SizedBox(height: AxiomSpace.sm),
              ],
            ],
          ),
        const SizedBox(height: AxiomSpace.xxl),

        const SectionHeader(title: 'Procedures'),
        if (detail.guides.isEmpty)
          Text('No procedures are written for this entry.', style: t.bodyMuted)
        else
          Column(
            children: [
              for (final guide in detail.guides) ...[
                AxiomCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(guide.title, style: t.titleMedium),
                      if (guide.summary != null) ...[
                        const SizedBox(height: AxiomSpace.xs),
                        Text(guide.summary!, style: t.bodySmall),
                      ],
                      const SizedBox(height: AxiomSpace.md),
                      Wrap(
                        spacing: AxiomSpace.md,
                        runSpacing: AxiomSpace.xs,
                        children: [
                          Text('${guide.steps.length} STEPS', style: t.label),
                          Text(
                            guide.isApproved
                                ? 'REVIEWED'
                                : 'NOT REVIEWED BY ANYONE',
                            style: t.label.copyWith(
                              color: guide.isApproved ? c.success : c.caution,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AxiomSpace.sm),
              ],
            ],
          ),
        const SizedBox(height: AxiomSpace.xl),
        if (reference.isSample)
          Text(
            'This is a development sample. It does not describe equipment '
            'that anyone owns, and nothing here is maintenance advice.',
            style: t.bodySmall.copyWith(color: c.caution),
          ),
      ],
    );
  }
}
