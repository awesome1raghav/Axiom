import 'package:flutter/widgets.dart';

import '../../app/tokens.dart';
import '../../core/domain/domain.dart';
import 'actions.dart';
import 'axiom_icons.dart';

/// Asks before something that cannot be taken back.
///
/// It states the consequence in the body rather than in the button, so the
/// person reads what will happen before they read what to press.
class ConfirmSheet extends StatelessWidget {
  const ConfirmSheet({
    super.key,
    required this.title,
    required this.body,
    required this.confirmLabel,
    this.cancelLabel = 'Cancel',
    this.destructive = false,
  });

  final String title;
  final String body;
  final String confirmLabel;
  final String cancelLabel;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    final t = context.ax.text;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        AxiomSpace.xl,
        AxiomSpace.lg,
        AxiomSpace.xl,
        AxiomSpace.xl,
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 3,
                decoration: BoxDecoration(
                  color: c.line,
                  borderRadius: AxiomRadius.pill,
                ),
              ),
            ),
            const SizedBox(height: AxiomSpace.lg),
            Semantics(header: true, child: Text(title, style: t.titleLarge)),
            const SizedBox(height: AxiomSpace.sm),
            Text(
              body,
              style: destructive
                  ? t.body.copyWith(color: c.danger)
                  : t.bodyMuted,
            ),
            const SizedBox(height: AxiomSpace.xl),
            PrimaryAction(
              label: confirmLabel,
              expand: true,
              glyph: destructive ? AxiomGlyph.trash : AxiomGlyph.check,
              onPressed: () => Navigator.of(context).pop(true),
            ),
            const SizedBox(height: AxiomSpace.sm),
            SecondaryAction(
              label: cancelLabel,
              expand: true,
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shows [sheet] over the current screen. Resolves false when dismissed.
Future<bool> showAxiomSheet(BuildContext context, Widget sheet) async {
  final result = await Navigator.of(context).push<bool>(
    PageRouteBuilder<bool>(
      opaque: false,
      barrierDismissible: true,
      barrierColor: const Color(0x66101216),
      barrierLabel: 'Dismiss',
      transitionDuration: AxiomMotion.state,
      reverseTransitionDuration: AxiomMotion.feedback,
      pageBuilder: (context, animation, secondary) => Align(
        alignment: Alignment.bottomCenter,
        child: sheet,
      ),
      transitionsBuilder: (context, animation, secondary, child) {
        if (MediaQuery.disableAnimationsOf(context)) return child;
        final curved = CurvedAnimation(
          parent: animation,
          curve: AxiomMotion.standard,
        );
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 1),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        );
      },
    ),
  );
  return result ?? false;
}

/// Explains what a capability needs before asking for it.
///
/// The person is told what will be accessed, what it is used for and where
/// it goes, before any system dialog appears — and the panel stays truthful
/// when the answer is that the capability does not exist yet.
class PermissionPanel extends StatelessWidget {
  const PermissionPanel({
    super.key,
    required this.title,
    required this.purpose,
    required this.dataHandling,
    required this.state,
    this.glyph = AxiomGlyph.camera,
    this.actionLabel,
    this.onAction,
    this.onDecline,
    this.declineLabel = 'Not now',
  });

  final String title;

  /// What the capability is for, in the person's terms.
  final String purpose;

  /// Where what it collects goes. Written plainly, no policy language.
  final String dataHandling;

  final CapabilityState state;
  final AxiomGlyph glyph;
  final String? actionLabel;
  final VoidCallback? onAction;
  final VoidCallback? onDecline;
  final String declineLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    final t = context.ax.text;
    final canAct = state == CapabilityState.needsPermission && onAction != null;

    return Container(
      padding: const EdgeInsets.all(AxiomSpace.xl),
      decoration: BoxDecoration(
        color: c.surfaceRaised,
        borderRadius: AxiomRadius.card,
        border: Border.all(color: c.lineSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AxiomIcon(glyph, size: 26, color: c.ink, strokeWidth: 1.4),
          const SizedBox(height: AxiomSpace.lg),
          Semantics(header: true, child: Text(title, style: t.titleLarge)),
          const SizedBox(height: AxiomSpace.sm),
          Text(purpose, style: t.bodyMuted),
          const SizedBox(height: AxiomSpace.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: AxiomIcon(
                  AxiomGlyph.info,
                  size: 15,
                  color: c.inkMuted,
                  strokeWidth: 1.4,
                ),
              ),
              const SizedBox(width: AxiomSpace.sm),
              Expanded(child: Text(dataHandling, style: t.bodySmall)),
            ],
          ),
          const SizedBox(height: AxiomSpace.lg),
          Text(state.label.toUpperCase(), style: t.label),
          const SizedBox(height: AxiomSpace.md),
          if (canAct)
            PrimaryAction(
              label: actionLabel ?? 'Continue',
              expand: true,
              onPressed: onAction,
            ),
          if (onDecline != null) ...[
            const SizedBox(height: AxiomSpace.sm),
            SecondaryAction(
              label: declineLabel,
              expand: true,
              onPressed: onDecline,
            ),
          ],
        ],
      ),
    );
  }
}
