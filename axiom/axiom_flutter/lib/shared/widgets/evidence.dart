import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/services.dart';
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
SourceReference? webEvidenceSource(EvidenceItem item) {
  final uri = Uri.tryParse(item.sourceId ?? '');
  if (uri == null ||
      !{'https', 'http'}.contains(uri.scheme) ||
      uri.host.isEmpty ||
      uri.userInfo.isNotEmpty) {
    return null;
  }
  return SourceReference(
    id: item.sourceId!,
    title: uri.host,
    status: SourceStatus.unverified,
    url: uri.toString(),
  );
}

class EvidenceRow extends StatelessWidget {
  const EvidenceRow({
    super.key,
    required this.item,
    this.componentName,
    this.suppressLimitations = false,
  });

  final EvidenceItem item;
  final String? componentName;
  final bool suppressLimitations;

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    final t = context.ax.text;

    final webSource = webEvidenceSource(item);
    final approved =
        item.id.startsWith('ev-web-reference-') && webSource != null;
    final summary = approved
        ? item.summary
              .split('\nSource:')
              .first
              .replaceFirst('You approved a suggested web reference: ', '')
        : item.summary;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AxiomSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          EvidenceBadge(kind: item.kind, isSample: item.isSample),
          const SizedBox(height: AxiomSpace.sm),
          Text(summary, style: t.body),
          if (webSource != null) EvidenceSourceLink(url: webSource.url!),
          if (componentName != null) ...[
            const SizedBox(height: AxiomSpace.xs),
            Text(componentName!, style: t.bodySmall),
          ],
          if (!suppressLimitations && item.limitations != null) ...[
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
                    approved
                        ? 'Reference approved for discussion. Exact model and revision are unverified.'
                        : item.limitations!,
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

/// Opening a source does not certify its content. Failed launches expose a
/// copyable URL rather than silently doing nothing.
class EvidenceSourceLink extends StatefulWidget {
  const EvidenceSourceLink({super.key, required this.url});
  final String url;
  @override
  State<EvidenceSourceLink> createState() => _EvidenceSourceLinkState();
}

class _EvidenceSourceLinkState extends State<EvidenceSourceLink> {
  bool failed = false;
  bool copied = false;
  @override
  Widget build(BuildContext context) {
    final uri = Uri.tryParse(widget.url);
    if (uri == null ||
        !{'https', 'http'}.contains(uri.scheme) ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextAction(
          label: 'Open source · ${uri.host}',
          onPressed: () async {
            bool opened = false;
            try {
              opened = await launchUrl(uri, webOnlyWindowName: '_blank');
            } catch (_) {
              opened = false;
            }
            if (mounted) setState(() => failed = !opened);
          },
        ),
        if (failed)
          Text(
            'Could not open source: ${widget.url}',
            style: context.ax.text.bodySmall,
          ),
        if (failed)
          TextAction(
            label: copied ? 'Link copied' : 'Copy source link',
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: widget.url));
              if (mounted) setState(() => copied = true);
            },
          ),
      ],
    );
  }
}
