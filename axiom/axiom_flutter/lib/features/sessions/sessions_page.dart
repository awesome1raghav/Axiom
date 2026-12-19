import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/routes.dart';
import '../../app/tokens.dart';
import '../../core/domain/domain.dart';
import '../../core/providers.dart';
import '../../shared/failure_text.dart';
import '../../shared/widgets/axiom_icons.dart';
import '../../shared/widgets/axiom_scaffold.dart';
import '../../shared/widgets/cards.dart';
import '../../shared/widgets/fields.dart';
import '../../shared/widgets/sheets.dart';
import '../../shared/widgets/states.dart';

/// F06 — Sessions.
///
/// Everything the person has worked on, newest first, each one honest about
/// whether it is identified, confirmed and saved.
class SessionsPage extends ConsumerStatefulWidget {
  const SessionsPage({super.key});

  @override
  ConsumerState<SessionsPage> createState() => _SessionsPageState();
}

class _SessionsPageState extends ConsumerState<SessionsPage> {
  final TextEditingController _search = TextEditingController();
  String _query = '';
  String? _deleteError;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _delete(InspectionSession session) async {
    final confirmed = await showAxiomSheet(
      context,
      ConfirmSheet(
        title: 'Delete this session?',
        body:
            'The captures, evidence and questions in "${session.title}" go '
            'with it. This cannot be undone.',
        confirmLabel: 'Delete session',
        destructive: true,
      ),
    );
    if (!confirmed || !mounted) return;
    setState(() => _deleteError = null);
    final photos = ref.read(photoCacheProvider);
    try {
      await ref.read(sessionRepositoryProvider).delete(session.id);
      for (final capture in session.captures) {
        photos.discard(capture.id);
      }
    } catch (error) {
      if (!mounted) return;
      setState(() => _deleteError = messageFor(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ax.text;
    final sessions = ref.watch(sessionsProvider);
    final gutter = AxiomSpace.gutter(MediaQuery.sizeOf(context).width);

    return AxiomScaffold(
      topBar: const AxiomTopBar(title: 'Sessions'),
      body: switch (sessions) {
        AsyncError(:final error) => InlineError(
          message: messageFor(error),
          onRetry: () => ref.invalidate(sessionsProvider),
        ),
        AsyncLoading() => const LoadingState(label: 'Opening your sessions'),
        AsyncValue(value: final value?) when value.isEmpty => EmptyState(
          glyph: AxiomGlyph.sessions,
          title: 'No sessions yet',
          body:
              'A session holds one object: what you captured, what you were '
              'told, and where each answer came from. Scanning something '
              'starts one.',
          actionLabel: 'Scan an object',
          onAction: () => Navigator.of(context).pushNamed(AxiomRoutes.scan),
        ),
        AsyncValue(value: final all?) => Builder(
          builder: (context) {
            final needle = _query.trim().toLowerCase();
            final value = needle.isEmpty
                ? all
                : all
                      .where((s) => s.title.toLowerCase().contains(needle))
                      .toList();
            return Column(
              children: [
                if (_deleteError case final message?)
                  InlineError(
                    title: 'Could not delete the session',
                    message: message,
                  ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    gutter,
                    AxiomSpace.md,
                    gutter,
                    AxiomSpace.sm,
                  ),
                  child: AxiomTextField(
                    controller: _search,
                    hint: 'Search your sessions',
                    glyph: AxiomGlyph.search,
                    semanticLabel: 'Search your sessions',
                    onChanged: (text) => setState(() => _query = text),
                  ),
                ),
                if (value.isEmpty)
                  Expanded(
                    child: EmptyState(
                      glyph: AxiomGlyph.search,
                      title: 'Nothing matches',
                      body: 'No session here has a name like that.',
                      actionLabel: 'Clear the search',
                      onAction: () {
                        _search.clear();
                        setState(() => _query = '');
                      },
                    ),
                  )
                else
                  Expanded(child: _list(value, gutter, t)),
              ],
            );
          },
        ),
      },
    );
  }

  Widget _list(
    List<InspectionSession> value,
    double gutter,
    AxiomTextStyles t,
  ) {
    final names = ref.watch(referenceNamesProvider);
    return ListView.separated(
      padding: EdgeInsets.fromLTRB(gutter, 0, gutter, gutter),
      itemCount: value.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: AxiomSpace.md),
      itemBuilder: (context, index) {
        if (index == value.length) {
          return Padding(
            padding: const EdgeInsets.only(top: AxiomSpace.lg),
            child: Text(
              value.first.saveState == SaveState.savedToAccount
                  ? 'These sessions are private to your account.'
                  : 'Sessions are held in memory until you close the app.',
              style: t.bodySmall,
            ),
          );
        }
        final session = value[index];
        return Dismissible(
          key: ValueKey(session.id),
          direction: DismissDirection.endToStart,
          confirmDismiss: (_) async {
            await _delete(session);
            // The repository drives the list; never let the swipe
            // remove a row the store still holds.
            return false;
          },
          background: const _DeleteBackground(),
          child: SessionCard(
            session: session,
            referenceName: session.referenceId == null
                ? null
                : names[session.referenceId],
            onTap: () => Navigator.of(
              context,
            ).pushNamed(AxiomRoutes.session(session.id)),
          ),
        );
      },
    );
  }
}

class _DeleteBackground extends StatelessWidget {
  const _DeleteBackground();

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    final t = context.ax.text;
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.symmetric(horizontal: AxiomSpace.lg),
      decoration: BoxDecoration(
        color: c.danger.withValues(alpha: .12),
        borderRadius: AxiomRadius.card,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AxiomIcon(AxiomGlyph.trash, size: 18, color: c.danger),
          const SizedBox(width: AxiomSpace.sm),
          Text('Delete', style: t.label.copyWith(color: c.danger)),
        ],
      ),
    );
  }
}
