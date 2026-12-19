import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../app/tokens.dart';
import '../../core/domain/domain.dart';
import '../../shared/widgets/actions.dart';
import '../../shared/widgets/axiom_icons.dart';
import '../../shared/widgets/evidence.dart';
import '../../shared/widgets/fields.dart';

/// The frame every workspace sheet sits in.
/// How far a glyph sits inside its own touch target.
const double _glyphInset = (AxiomSpace.touch - 22) / 2;

class WorkspaceSheet extends StatelessWidget {
  const WorkspaceSheet({
    super.key,
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final gutter = AxiomSpace.gutter(MediaQuery.sizeOf(context).width);
    final c = context.ax.colors;
    final t = context.ax.text;

    return Container(
      width: double.infinity,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * .82,
      ),
      decoration: BoxDecoration(
        color: c.surfaceRaised,
        borderRadius: AxiomRadius.sheet,
        border: Border(top: BorderSide(color: c.line)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: AxiomSpace.md),
            Container(
              width: 36,
              height: 3,
              decoration: BoxDecoration(
                color: c.line,
                borderRadius: AxiomRadius.pill,
              ),
            ),
            Padding(
              // The close glyph sits inside a touch target, so its own
              // edge is pulled back to the gutter the title starts on.
              padding: EdgeInsets.fromLTRB(
                gutter,
                AxiomSpace.lg,
                (gutter - _glyphInset).clamp(0.0, gutter),
                AxiomSpace.sm,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(title, style: t.titleLarge),
                    ),
                  ),
                  IconControl(
                    glyph: AxiomGlyph.close,
                    semanticLabel: 'Close',
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ],
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                // The same gutter the page behind the sheet uses, so
                // nothing shifts sideways when the sheet opens.
                padding: EdgeInsets.fromLTRB(gutter, 0, gutter, AxiomSpace.xl),
                children: children,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// F19 — one selected component.
class PartDetailSheet extends StatelessWidget {
  const PartDetailSheet({
    super.key,
    required this.component,
    required this.components,
    required this.sources,
    required this.revisionStatus,
    this.onAsk,
  });

  final ComponentRef component;
  final List<ComponentRef> components;
  final List<SourceReference> sources;
  final RevisionStatus revisionStatus;
  final VoidCallback? onAsk;

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    final t = context.ax.text;
    final related = component.relations;
    final linked = sources
        .where((s) => component.sourceIds.contains(s.id))
        .toList();

    return WorkspaceSheet(
      title: component.name,
      children: [
        Text(component.id, style: t.mono.copyWith(color: c.inkMuted)),
        const SizedBox(height: AxiomSpace.md),
        Text(
          component.description ??
              'No description is documented for this part.',
          style: t.body,
        ),
        const SizedBox(height: AxiomSpace.lg),
        if (!revisionStatus.isTrustworthy)
          Text(
            'The physical revision is unconfirmed, so nothing here should be '
            'treated as a compatibility or fitment claim.',
            style: t.bodySmall.copyWith(color: c.caution),
          ),
        const SizedBox(height: AxiomSpace.xl),
        const SectionHeader(title: 'In the 3D model'),
        Text(
          component.hasModelNode
              ? 'This part exists as a node in the reference model.'
              : 'This part is not present in any bundled 3D model, so it '
                    'cannot be isolated or shown in three dimensions.',
          style: t.bodySmall,
        ),
        if (related.isNotEmpty) ...[
          const SizedBox(height: AxiomSpace.xl),
          const SectionHeader(title: 'Relations'),
          for (final relation in related)
            Padding(
              padding: const EdgeInsets.only(bottom: AxiomSpace.xs),
              child: Text(
                '${relation.kind.label} · '
                '${components.where((x) => x.id == relation.componentId).map((x) => x.name).firstOrNull ?? relation.componentId}',
                style: t.bodySmall,
              ),
            ),
        ],
        const SizedBox(height: AxiomSpace.xl),
        const SectionHeader(title: 'Sources'),
        if (linked.isEmpty)
          Text('No source is attached to this part.', style: t.bodyMuted)
        else
          for (final source in linked) ...[
            SourceCard(source: source),
            const SizedBox(height: AxiomSpace.sm),
          ],
        const SizedBox(height: AxiomSpace.xl),
        PrimaryAction(
          label: 'Ask about this part',
          expand: true,
          onPressed: onAsk == null
              ? null
              : () {
                  Navigator.of(context).maybePop();
                  onAsk!();
                },
        ),
      ],
    );
  }
}

/// F17 — why a claim appears.
class EvidenceDetailSheet extends StatelessWidget {
  const EvidenceDetailSheet({
    super.key,
    required this.item,
    this.componentName,
    this.source,
  });

  final EvidenceItem item;
  final String? componentName;
  final SourceReference? source;

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    final t = context.ax.text;

    return WorkspaceSheet(
      title: 'Where this came from',
      children: [
        EvidenceBadge(kind: item.kind, isSample: item.isSample),
        const SizedBox(height: AxiomSpace.md),
        Text(item.summary, style: t.body),
        const SizedBox(height: AxiomSpace.xl),
        _Fact(label: 'Kind', value: item.kind.label),
        _Fact(label: 'Recorded', value: item.createdAt.toIso8601String()),
        if (componentName != null) _Fact(label: 'Part', value: componentName!),
        if (item.captureId != null)
          _Fact(label: 'From capture', value: item.captureId!),
        _Fact(
          label: 'Source',
          value: source?.title ?? 'None attached',
          tint: source == null ? c.caution : null,
        ),
        const SizedBox(height: AxiomSpace.lg),
        if (source != null) ...[
          SourceCard(source: source!),
          if (source!.url case final url?) EvidenceSourceLink(url: url),
        ],
        const SizedBox(height: AxiomSpace.lg),
        const SectionHeader(title: 'What this cannot tell you'),
        Text(
          item.limitations ??
              'No limitation was recorded with this item, which does not '
                  'mean there is none.',
          style: t.bodySmall.copyWith(color: c.caution),
        ),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value, this.tint});

  final String label;
  final String value;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    final t = context.ax.text;
    return Padding(
      padding: const EdgeInsets.only(bottom: AxiomSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(), style: t.label),
          const SizedBox(height: 2),
          Text(value, style: t.bodySmall.copyWith(color: tint ?? c.ink)),
        ],
      ),
    );
  }
}

/// F18 — the workflows that apply to this object.
///
/// Unsupported tools are shown with the reason they are unsupported, not
/// hidden and not silently dead.
class ObjectToolsSheet extends StatelessWidget {
  const ObjectToolsSheet({
    super.key,
    required this.entries,
  });

  final List<ToolEntry> entries;

  @override
  Widget build(BuildContext context) {
    return WorkspaceSheet(
      title: 'Tools',
      children: [
        for (final entry in entries) _ToolRow(entry: entry),
      ],
    );
  }
}

class ToolEntry {
  const ToolEntry({
    required this.label,
    required this.description,
    required this.glyph,
    this.onTap,
  });

  final String label;

  /// What it does, or why it cannot be used.
  final String description;
  final AxiomGlyph glyph;
  final VoidCallback? onTap;

  bool get enabled => onTap != null;
}

class _ToolRow extends StatelessWidget {
  const _ToolRow({required this.entry});

  final ToolEntry entry;

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    final t = context.ax.text;
    final tint = entry.enabled ? c.ink : c.inkFaint;

    return GestureDetector(
      onTap: entry.onTap == null
          ? null
          : () {
              Navigator.of(context).maybePop();
              entry.onTap!();
            },
      behavior: HitTestBehavior.opaque,
      child: Semantics(
        button: true,
        enabled: entry.enabled,
        label: '${entry.label}. ${entry.description}',
        excludeSemantics: true,
        child: Container(
          constraints: const BoxConstraints(minHeight: AxiomSpace.touch),
          padding: const EdgeInsets.symmetric(vertical: AxiomSpace.md),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: c.lineSoft)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: AxiomIcon(entry.glyph, size: 19, color: tint),
              ),
              const SizedBox(width: AxiomSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.label,
                      style: t.titleMedium.copyWith(color: tint),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      entry.description,
                      style: t.bodySmall.copyWith(
                        color: entry.enabled ? c.inkMuted : c.caution,
                      ),
                    ),
                  ],
                ),
              ),
              if (entry.enabled)
                AxiomIcon(
                  AxiomGlyph.chevronRight,
                  size: 18,
                  color: c.inkFaint,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Collects a user observation as first-class evidence.
class AddObservationSheet extends StatefulWidget {
  const AddObservationSheet({super.key, this.componentName, this.initialText});

  final String? componentName;
  final String? initialText;

  @override
  State<AddObservationSheet> createState() => _AddObservationSheetState();
}

class _AddObservationSheetState extends State<AddObservationSheet> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialText,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ax.text;
    return WorkspaceSheet(
      title: 'Add an observation',
      children: [
        Text(
          widget.componentName == null
              ? 'In your own words. It is recorded as something you confirmed, '
                    'not as something AXIOM found.'
              : 'About ${widget.componentName}. Recorded as something you '
                    'confirmed, not as something AXIOM found.',
          style: t.bodyMuted,
        ),
        const SizedBox(height: AxiomSpace.lg),
        AxiomTextField(
          controller: _controller,
          hint: 'What did you see?',
          autofocus: true,
          textInputAction: TextInputAction.done,
          onSubmitted: (value) => Navigator.of(context).pop(value.trim()),
        ),
        const SizedBox(height: AxiomSpace.lg),
        PrimaryAction(
          label: 'Record observation',
          expand: true,
          onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
        ),
      ],
    );
  }
}
