import 'package:flutter/widgets.dart';

import '../../app/tokens.dart';
import '../../core/domain/domain.dart';
import 'actions.dart';
import 'axiom_icons.dart';

/// The provenance of a single claim, printed next to it.
///
/// Badges are typographic rather than colourful: at a glance the page reads
/// as one calm system, and the distinction is in the word, which is the part
/// that actually carries the meaning.
class EvidenceBadge extends StatelessWidget {
  const EvidenceBadge({
    super.key,
    required this.kind,
    this.isSample = false,
    this.onDark = false,
  });

  /// A bare `Sample` badge, where there is no claim to attribute.
  const EvidenceBadge.sample({super.key, this.onDark = false})
    : kind = null,
      isSample = true;

  final EvidenceKind? kind;
  final bool isSample;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final c = onDark ? AxiomTokens.dark.colors : context.ax.colors;
    final t = onDark ? AxiomTokens.dark.text : context.ax.text;

    Color tint(EvidenceKind k) => switch (k) {
      EvidenceKind.observed => c.ink,
      EvidenceKind.reference => c.accent,
      EvidenceKind.measured => c.success,
      EvidenceKind.userConfirmed => c.ink,
      EvidenceKind.inferred => c.caution,
    };

    final labels = <(String, Color)>[
      if (kind != null) (kind!.label, tint(kind!)),
      if (isSample) ('Sample', c.caution),
    ];

    return Wrap(
      spacing: AxiomSpace.xs,
      runSpacing: AxiomSpace.xs,
      children: [
        for (final (label, color) in labels)
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AxiomSpace.sm,
              vertical: 3,
            ),
            decoration: BoxDecoration(
              borderRadius: AxiomRadius.pill,
              border: Border.all(color: color.withValues(alpha: .45)),
            ),
            child: Text(
              label.toUpperCase(),
              style: t.label.copyWith(color: color),
            ),
          ),
      ],
    );
  }
}

/// A document behind a claim, and whether it can actually be opened.
///
/// A source that is named but not bundled is still listed, marked
/// unavailable. Hiding it would make the record look more complete than it
/// is, which is the failure this whole taxonomy exists to prevent.
class SourceCard extends StatelessWidget {
  const SourceCard({super.key, required this.source, this.onOpen});

  final SourceReference source;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    final t = context.ax.text;
    final openable = source.canOpen && onOpen != null;

    return Container(
      padding: const EdgeInsets.all(AxiomSpace.md),
      decoration: BoxDecoration(
        color: c.surfaceRaised,
        borderRadius: AxiomRadius.card,
        border: Border.all(color: c.lineSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: AxiomIcon(
                  AxiomGlyph.evidence,
                  size: 18,
                  color: openable ? c.accent : c.inkFaint,
                ),
              ),
              const SizedBox(width: AxiomSpace.sm),
              Expanded(child: Text(source.title, style: t.titleMedium)),
            ],
          ),
          const SizedBox(height: AxiomSpace.sm),
          Row(
            children: [
              Text(
                source.status.label,
                style: t.label.copyWith(
                  color: source.status == SourceStatus.available
                      ? c.inkMuted
                      : c.caution,
                ),
              ),
              if (source.revision != null) ...[
                const SizedBox(width: AxiomSpace.sm),
                Text('REV ${source.revision}', style: t.label),
              ],
              const Spacer(),
              if (openable) TextAction(label: 'Open', onPressed: onOpen),
            ],
          ),
        ],
      ),
    );
  }
}

/// One recorded piece of evidence, with its badge and its limitations.
class EvidenceRow extends StatelessWidget {
  const EvidenceRow({super.key, required this.item, this.componentName});

  final EvidenceItem item;
  final String? componentName;

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    final t = context.ax.text;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AxiomSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          EvidenceBadge(kind: item.kind, isSample: item.isSample),
          const SizedBox(height: AxiomSpace.sm),
          Text(item.summary, style: t.body),
          if (componentName != null) ...[
            const SizedBox(height: AxiomSpace.xs),
            Text(componentName!, style: t.bodySmall),
          ],
          if (item.limitations != null) ...[
            const SizedBox(height: AxiomSpace.sm),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: AxiomIcon(
                    AxiomGlyph.info,
                    size: 15,
                    color: c.caution,
                    strokeWidth: 1.4,
                  ),
                ),
                const SizedBox(width: AxiomSpace.sm),
                Expanded(
                  child: Text(
                    item.limitations!,
                    style: t.bodySmall.copyWith(color: c.caution),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
