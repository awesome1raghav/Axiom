import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/tokens.dart';
import '../../core/domain/domain.dart';
import '../../core/providers.dart';
import '../../shared/failure_text.dart';
import '../../shared/widgets/actions.dart';
import '../../shared/widgets/axiom_scaffold.dart';
import '../../shared/widgets/fields.dart';
import '../../shared/widgets/states.dart';

/// F13 — share readiness.
///
/// Shows the session's storage scope and exports a plain-text summary.
class SharePage extends ConsumerStatefulWidget {
  const SharePage({super.key, required this.sessionId});

  final String sessionId;

  @override
  ConsumerState<SharePage> createState() => _SharePageState();
}

class _SharePageState extends ConsumerState<SharePage> {
  String? _notice;

  String _summaryOf(InspectionSession session, String? referenceName) {
    final lines = <String>[
      'AXIOM session — ${session.title}',
      'Reference: ${referenceName ?? 'none chosen'}',
      'Revision: ${session.revisionStatus.label}',
      'Captures: ${session.captures.length}',
      '',
      'Evidence:',
      if (session.evidence.isEmpty)
        '  (none recorded)'
      else
        for (final item in session.evidence)
          '  - [${item.badges.join(', ')}] ${item.summary}'
              '${item.limitations == null ? '' : '\n      Limits: ${item.limitations}'}',
      '',
      'Questions:',
      if (session.conversation.isEmpty)
        '  (none asked)'
      else
        for (final turn in session.conversation)
          '  ${turn.isFromPerson ? 'You' : 'AXIOM'}: ${turn.text}'
              '${turn.isFromPerson ? '' : ' [${turn.status.label}]'}',
      '',
      if (session.saveState == SaveState.savedToAccount)
        'Saved to a private AXIOM account.'
      else
        'Written on this device. Nothing in this session was synced or shared.',
    ];
    return lines.join('\n');
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ax.text;
    final c = context.ax.colors;
    final session = ref.watch(sessionProvider(widget.sessionId));
    final names = ref.watch(referenceNamesProvider);
    final sync = ref.watch(sessionSyncProvider(widget.sessionId));
    final gutter = AxiomSpace.readableInset(MediaQuery.sizeOf(context).width);

    return AxiomScaffold(
      topBar: AxiomTopBar(
        eyebrow: 'Session',
        title: 'Share',
        onBack: () => Navigator.of(context).maybePop(),
      ),
      body: switch (session) {
        AsyncError(:final error) => InlineError(message: messageFor(error)),
        AsyncLoading() => const LoadingState(label: 'Opening the session'),
        AsyncValue(:final value?) => ListView(
          padding: EdgeInsets.fromLTRB(gutter, AxiomSpace.lg, gutter, gutter),
          children: [
            Text(value.title, style: t.titleLarge),
            const SizedBox(height: AxiomSpace.xs),
            Text(
              '${value.captures.length} capture(s) · '
              '${value.evidence.length} evidence · '
              '${value.conversation.length} message(s)',
              style: t.mono.copyWith(color: c.inkMuted),
            ),
            const SizedBox(height: AxiomSpace.xl),

            if (value.saveState == SaveState.savedToAccount)
              const StatusBanner(
                title: 'Private to your account',
                message:
                    'Sign in to your account on another device to reopen this session.',
              )
            else
              const StatusBanner(
                title: 'Nothing is shared',
                tone: BannerTone.caution,
                message:
                    'This session stays on this device until you close the app.',
              ),
            const SizedBox(height: AxiomSpace.xl),

            const SectionHeader(title: 'Access'),
            _Row(
              label: 'Who can see this',
              value: AccessScope.justYou.label,
            ),
            _Row(label: 'Where it lives', value: value.saveState.label),
            _Row(
              label: 'Sync',
              value: switch (sync) {
                AsyncError() => 'Could not check the server',
                AsyncLoading() => 'Checking storage',
                AsyncValue(:final value?) => value.syncStatus.label,
              },
              tint: sync.hasError ? c.caution : null,
            ),
            _Row(label: 'Participants', value: 'None'),
            const SizedBox(height: AxiomSpace.xl),

            const SectionHeader(title: 'Invite'),
            Text(
              'Invitations are unavailable. You can copy a written summary below.',
              style: t.bodyMuted,
            ),
            const SizedBox(height: AxiomSpace.lg),
            const SecondaryAction(
              label: 'Invite someone',
              expand: true,
              onPressed: null,
            ),
            const SizedBox(height: AxiomSpace.xxl),

            const SectionHeader(
              title: 'What you can do now',
              caption: 'This works, and it does not touch the network.',
            ),
            PrimaryAction(
              label: 'Copy a written summary',
              expand: true,
              onPressed: () async {
                final text = _summaryOf(
                  value,
                  value.referenceId == null ? null : names[value.referenceId],
                );
                await Clipboard.setData(ClipboardData(text: text));
                if (!context.mounted) return;
                setState(
                  () => _notice =
                      'Summary copied. It carries every evidence label and '
                      'limitation with it.',
                );
              },
            ),
            if (_notice != null) ...[
              const SizedBox(height: AxiomSpace.md),
              StatusBanner(message: _notice!, tone: BannerTone.accent),
            ],
          ],
        ),
      },
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value, this.tint});

  final String label;
  final String value;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    final t = context.ax.text;
    return Container(
      constraints: const BoxConstraints(minHeight: 44),
      padding: const EdgeInsets.symmetric(vertical: AxiomSpace.sm),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.lineSoft)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(), style: t.label),
          const SizedBox(height: 2),
          Text(value, style: t.body.copyWith(color: tint ?? c.ink)),
        ],
      ),
    );
  }
}
