import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/routes.dart';
import '../../app/tokens.dart';
import '../../core/domain/domain.dart';
import '../../core/providers.dart';
import '../../shared/failure_text.dart';
import '../../shared/widgets/actions.dart';
import '../../shared/widgets/axiom_icons.dart';
import '../../shared/widgets/axiom_scaffold.dart';
import '../../shared/widgets/cards.dart';
import '../../shared/widgets/fields.dart';
import '../../shared/widgets/states.dart';

/// F01 — Home.
///
/// One obvious thing to do, the work already in progress, and a plain
/// statement of what this build can actually do. Nothing is promised here
/// that the app cannot deliver when tapped.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.ax.colors;
    final t = context.ax.text;
    final capabilities = ref.watch(capabilitiesProvider);
    final recent = ref.watch(recentSessionsProvider);
    final names = ref.watch(referenceNamesProvider);
    final gutter = AxiomSpace.gutter(MediaQuery.sizeOf(context).width);

    return AxiomScaffold(
      topBar: AxiomTopBar(
        showDivider: false,
        leading: IconControl(
          glyph: AxiomGlyph.home,
          semanticLabel: 'Home',
          onPressed: () {
            final navigator = Navigator.of(context);
            var onLanding = false;
            navigator.popUntil((route) {
              final path = route.settings.name;
              onLanding = path == '/' || path == AxiomRoutes.home;
              return onLanding || route.isFirst;
            });
            if (!onLanding) navigator.pushReplacementNamed(AxiomRoutes.home);
          },
        ),
        actions: [
          IconControl(
            glyph: AxiomGlyph.settings,
            semanticLabel: 'Settings',
            onPressed: () =>
                Navigator.of(context).pushNamed(AxiomRoutes.settings),
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(gutter, AxiomSpace.sm, gutter, gutter),
        children: [
          _Hero(
            onScan: () => Navigator.of(context).pushNamed(AxiomRoutes.scan),
          ),
          const SizedBox(height: AxiomSpace.md),
          LayoutBuilder(
            builder: (context, box) {
              final columns = box.maxWidth >= 560 ? 3 : 2;
              final tileWidth =
                  (box.maxWidth - AxiomSpace.md * (columns - 1)) / columns;
              final tiles = [
                _Tile(
                  glyph: AxiomGlyph.scan,
                  title: 'Live guidance',
                  caption: 'Labels on barcodes, spoken coaching',
                  onTap: () =>
                      Navigator.of(context).pushNamed(AxiomRoutes.scanLive),
                ),
                _Tile(
                  glyph: AxiomGlyph.library,
                  title: 'Browse the library',
                  caption: 'References and their parts',
                  onTap: () =>
                      Navigator.of(context).pushNamed(AxiomRoutes.library),
                ),
                _Tile(
                  glyph: AxiomGlyph.layers,
                  title: 'Sessions',
                  caption: 'Captures, answers, evidence',
                  onTap: () =>
                      Navigator.of(context).pushNamed(AxiomRoutes.sessions),
                ),
                _Tile(
                  glyph: AxiomGlyph.cube,
                  title: 'Shared packages',
                  caption: 'Printed dates, reviewed with your team',
                  onTap: () =>
                      Navigator.of(context).pushNamed(AxiomRoutes.shared),
                ),
                _Tile(
                  glyph: AxiomGlyph.settings,
                  title: 'AI services',
                  caption: 'Connect a key to ask questions',
                  onTap: () =>
                      Navigator.of(context).pushNamed(AxiomRoutes.settings),
                ),
              ];
              return Column(
                children: [
                  for (var i = 0; i < tiles.length; i += columns)
                    Padding(
                      padding: EdgeInsets.only(
                        bottom: i + columns < tiles.length ? AxiomSpace.md : 0,
                      ),
                      child: IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (var j = i; j < i + columns; j++) ...[
                              if (j > i) const SizedBox(width: AxiomSpace.md),
                              SizedBox(
                                width: tileWidth,
                                child: j < tiles.length
                                    ? tiles[j]
                                    : const SizedBox.shrink(),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: AxiomSpace.xl),
          _BuildStatus(capabilities: capabilities),
          if (ref.watch(inspectionClientProvider) != null &&
              capabilities.sessionStorage != CapabilityState.ready)
            Padding(
              padding: const EdgeInsets.only(top: AxiomSpace.md),
              child: TextAction(
                label: 'Sign in to keep your sessions',
                onPressed: () =>
                    Navigator.of(context).pushNamed(AxiomRoutes.settings),
              ),
            ),
          const SizedBox(height: AxiomSpace.xxl),
          SectionHeader(
            title: 'Continue',
            trailing: TextAction(
              label: 'All sessions',
              flushEnd: true,
              onPressed: () =>
                  Navigator.of(context).pushNamed(AxiomRoutes.sessions),
            ),
          ),
          switch (recent) {
            AsyncError(:final error) => InlineError(
              message: messageFor(error),
              onRetry: () => ref.invalidate(sessionsProvider),
            ),
            AsyncLoading() => const LoadingState(
              label: 'Opening your sessions',
              compact: true,
            ),
            AsyncValue(:final value?) when value.isEmpty => Container(
              padding: const EdgeInsets.all(AxiomSpace.lg),
              decoration: BoxDecoration(
                borderRadius: AxiomRadius.card,
                border: Border.all(color: c.lineSoft),
              ),
              child: Text(
                'Nothing in progress. A session starts when you scan '
                'something or open a reference.',
                style: t.bodyMuted,
              ),
            ),
            AsyncValue(:final value?) => Column(
              children: [
                for (final session in value) ...[
                  SessionCard(
                    session: session,
                    referenceName: session.referenceId == null
                        ? null
                        : names[session.referenceId],
                    onTap: () => Navigator.of(
                      context,
                    ).pushNamed(AxiomRoutes.session(session.id)),
                  ),
                  const SizedBox(height: AxiomSpace.md),
                ],
              ],
            ),
          },
        ],
      ),
    );
  }
}

/// What works today, said once, where it cannot be missed.
class _BuildStatus extends StatelessWidget {
  const _BuildStatus({required this.capabilities});

  final AppCapabilities capabilities;

  @override
  Widget build(BuildContext context) {
    final missing = <String>[
      if (!capabilities.camera.isUsable &&
          capabilities.camera != CapabilityState.needsPermission)
        'live camera capture',
      if (!capabilities.recognition.isUsable) 'automatic matching',
      if (!capabilities.spatialModel.isUsable) 'interactive 3D',
      if (capabilities.answers != CapabilityState.ready) 'AI answers',
    ];

    if (missing.isEmpty) return const SizedBox.shrink();

    return StatusBanner(
      title: 'Sample preview',
      tone: BannerTone.caution,
      message:
          'The library contains sample references. This preview does not '
          'include ${missing.join(', ')}.',
    );
  }
}

/// The one thing to do first, on a lit card.
class _Hero extends StatelessWidget {
  const _Hero({required this.onScan});

  final VoidCallback onScan;

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    final t = context.ax.text;
    return Container(
      padding: const EdgeInsets.all(AxiomSpace.xl),
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.all(AxiomRadius.lg),
        border: Border.all(color: c.lineSoft),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [c.surfaceRaised, c.surface, c.accentSurface],
          stops: const [0, .55, 1],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('AXIOM', style: t.label),
          const SizedBox(height: AxiomSpace.md),
          Text('Understand what’s in front of you.', style: t.displayLarge),
          const SizedBox(height: AxiomSpace.md),
          Text(
            'Capture an object or use a sample, then choose a reference and inspect its parts.',
            style: t.bodyMuted,
          ),
          const SizedBox(height: AxiomSpace.xl),
          PrimaryAction(
            label: 'Scan an object',
            glyph: AxiomGlyph.scan,
            expand: true,
            onPressed: onScan,
          ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.glyph,
    required this.title,
    required this.caption,
    required this.onTap,
  });

  final AxiomGlyph glyph;
  final String title;
  final String caption;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    final t = context.ax.text;
    return Semantics(
      button: true,
      label: title,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          constraints: const BoxConstraints(minHeight: 118),
          padding: const EdgeInsets.all(AxiomSpace.lg),
          decoration: BoxDecoration(
            color: c.surfaceRaised,
            borderRadius: AxiomRadius.card,
            border: Border.all(color: c.lineSoft),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: c.accentSurface,
                  shape: BoxShape.circle,
                ),
                child: AxiomIcon(glyph, size: 18, color: c.accent),
              ),
              const SizedBox(height: AxiomSpace.md),
              Text(title, style: t.titleMedium, maxLines: 2),
              const SizedBox(height: 2),
              Text(caption, style: t.bodySmall, maxLines: 2),
            ],
          ),
        ),
      ),
    );
  }
}
