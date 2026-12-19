import 'package:flutter/widgets.dart';

import '../../app/tokens.dart';
import '../../core/domain/domain.dart';
import '../../widgets/interactive.dart';
import 'axiom_icons.dart';

/// The shared frame for everything tappable in a list.
class AxiomCard extends StatelessWidget {
  const AxiomCard({
    super.key,
    required this.child,
    this.onTap,
    this.semanticLabel,
    this.padding = const EdgeInsets.all(AxiomSpace.lg),
  });

  final Widget child;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;

    Widget frame(AxiomInteractionState state) => AnimatedContainer(
      duration: AxiomMotion.feedback,
      curve: AxiomMotion.standard,
      padding: padding,
      decoration: BoxDecoration(
        color: state.pressed ? c.accentSurface : c.surfaceRaised,
        borderRadius: AxiomRadius.card,
        border: Border.all(
          color: state.lit ? c.accent : c.lineSoft,
          width: state.focused ? 2 : 1,
        ),
      ),
      child: child,
    );

    if (onTap == null) {
      return frame(
        const AxiomInteractionState(
          hovered: false,
          focused: false,
          pressed: false,
          pointer: null,
        ),
      );
    }
    return AxiomInteractive(
      onTap: onTap,
      semanticLabel: semanticLabel,
      builder: (context, state) => frame(state),
    );
  }
}

/// One of the person's sessions, as it appears in a list.
///
/// It leads with what the session is of and follows with what is still
/// unsettled about it — unidentified, unconfirmed, held only in memory —
/// because those are the facts that decide whether it is worth opening.
class SessionCard extends StatelessWidget {
  const SessionCard({
    super.key,
    required this.session,
    required this.referenceName,
    this.onTap,
  });

  final InspectionSession session;

  /// Resolved by the caller; null when the object is unidentified.
  final String? referenceName;

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    final t = context.ax.text;

    final notes = <String>[
      if (!session.isIdentified)
        'Unidentified'
      else if (!session.revisionStatus.isTrustworthy)
        session.revisionStatus.label,
      session.saveState.label,
      if (session.isSample) 'Sample',
    ];

    return AxiomCard(
      onTap: onTap,
      semanticLabel: '${session.title}, ${notes.join(', ')}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  session.title,
                  style: t.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              AxiomIcon(
                AxiomGlyph.chevronRight,
                size: 18,
                color: c.inkFaint,
              ),
            ],
          ),
          if (referenceName != null) ...[
            const SizedBox(height: AxiomSpace.xs),
            Text(
              referenceName!,
              style: t.bodySmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          const SizedBox(height: AxiomSpace.md),
          Row(
            children: [
              Text(
                '${session.captures.length} captures',
                style: t.mono.copyWith(color: c.inkMuted),
              ),
              const SizedBox(width: AxiomSpace.md),
              Text(
                '${session.evidence.length} evidence',
                style: t.mono.copyWith(color: c.inkMuted),
              ),
            ],
          ),
          const SizedBox(height: AxiomSpace.sm),
          Text(notes.join(' · '), style: t.label),
        ],
      ),
    );
  }
}

/// A reference, as it appears in the library.
class ObjectSummary extends StatelessWidget {
  const ObjectSummary({super.key, required this.reference, this.onTap});

  final ObjectReference reference;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    final t = context.ax.text;
    final blocked = !reference.availability.canOpenSession;

    return AxiomCard(
      onTap: onTap,
      semanticLabel: '${reference.name}, ${reference.availability.label}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(reference.name, style: t.titleMedium)),
              if (!blocked)
                AxiomIcon(
                  AxiomGlyph.chevronRight,
                  size: 18,
                  color: c.inkFaint,
                ),
            ],
          ),
          if (reference.designation.isNotEmpty) ...[
            const SizedBox(height: AxiomSpace.xs),
            Text(
              reference.designation,
              style: t.mono.copyWith(color: c.inkMuted),
            ),
          ],
          const SizedBox(height: AxiomSpace.sm),
          Text(
            reference.summary,
            style: t.bodySmall,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AxiomSpace.md),
          Text(
            [
              reference.category.toUpperCase(),
              reference.availability.label.toUpperCase(),
              if (reference.isSample) 'SAMPLE',
            ].join(' · '),
            style: t.label.copyWith(
              color: blocked ? c.caution : c.inkMuted,
            ),
          ),
        ],
      ),
    );
  }
}

/// One documented part, in a list of them.
///
/// `hasModelNode` decides whether the row offers to show the part in 3D. A
/// row without one says nothing about 3D at all, rather than offering a
/// control that would do nothing.
class ComponentRow extends StatelessWidget {
  const ComponentRow({
    super.key,
    required this.component,
    this.selected = false,
    this.onTap,
  });

  final ComponentRef component;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    final t = context.ax.text;

    return AxiomInteractive(
      onTap: onTap,
      semanticLabel: component.name,
      builder: (context, state) {
        return Semantics(
          selected: selected,
          child: AnimatedContainer(
            duration: AxiomMotion.feedback,
            curve: AxiomMotion.standard,
            constraints: const BoxConstraints(minHeight: AxiomSpace.touch),
            padding: const EdgeInsets.symmetric(
              horizontal: AxiomSpace.md,
              vertical: AxiomSpace.md,
            ),
            decoration: BoxDecoration(
              color: selected
                  ? c.accentSurface
                  : state.pressed
                  ? c.lineSoft
                  : null,
              border: Border(
                left: BorderSide(
                  color: selected ? c.accent : const Color(0x00000000),
                  width: 2,
                ),
                bottom: BorderSide(color: c.lineSoft),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(component.name, style: t.titleMedium),
                      if (component.description != null) ...[
                        const SizedBox(height: AxiomSpace.xs),
                        Text(component.description!, style: t.bodySmall),
                      ],
                      if (!component.hasModelNode) ...[
                        const SizedBox(height: AxiomSpace.xs),
                        Text('NOT IN THE 3D MODEL', style: t.label),
                      ],
                    ],
                  ),
                ),
                if (component.hasModelNode)
                  Padding(
                    padding: const EdgeInsets.only(left: AxiomSpace.sm),
                    child: AxiomIcon(
                      AxiomGlyph.cube,
                      size: 18,
                      color: selected ? c.accent : c.inkFaint,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
