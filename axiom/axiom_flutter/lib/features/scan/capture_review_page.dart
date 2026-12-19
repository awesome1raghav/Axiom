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
import '../../shared/widgets/states.dart';
import 'scan_state.dart';
import 'start_session.dart';

/// F03 — Capture review.
///
/// The frame is held here and goes nowhere until the person says so. Where
/// an editor or redaction tool does not exist, the screen says that rather
/// than offering a control that would do nothing.
class CaptureReviewPage extends ConsumerStatefulWidget {
  const CaptureReviewPage({super.key, this.sessionId});

  final String? sessionId;

  @override
  ConsumerState<CaptureReviewPage> createState() => _CaptureReviewPageState();
}

class _CaptureReviewPageState extends ConsumerState<CaptureReviewPage> {
  bool _saving = false;
  String? _error;

  Future<void> _use(CaptureRecord capture) async {
    final id = widget.sessionId;
    if (id == null) {
      Navigator.of(context).pushNamed(AxiomRoutes.scanMatch);
      return;
    }
    if (_saving) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final repository = ref.read(sessionRepositoryProvider);
    try {
      final session = await repository.session(id);
      if (!session.captures.any((item) => item.id == capture.id)) {
        await repository.save(
          session.copyWith(
            captures: [...session.captures, captureForSession(capture, id)],
            evidence: [...session.evidence, evidenceForCapture(capture, id)],
          ),
        );
      }
      if (!mounted) return;
      ref.read(scanControllerProvider.notifier).reset(keepPhoto: true);
      Navigator.of(context).popUntil(
        (route) =>
            route.settings.name == AxiomRoutes.session(id) || route.isFirst,
      );
    } catch (error) {
      if (mounted) setState(() => _error = messageFor(error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ax.text;
    final state = ref.watch(scanControllerProvider);
    final controller = ref.read(scanControllerProvider.notifier);
    final capture = state.capture;
    final gutter = AxiomSpace.readableInset(MediaQuery.sizeOf(context).width);

    if (capture == null) {
      return AxiomScaffold(
        topBar: AxiomTopBar(
          title: 'Review',
          onBack: () => Navigator.of(context).maybePop(),
        ),
        body: EmptyState(
          title: 'Nothing captured',
          body: 'There is no held frame to review.',
          actionLabel: 'Back to scan',
          onAction: () => Navigator.of(context).maybePop(),
        ),
      );
    }

    return AxiomScaffold(
      topBar: AxiomTopBar(
        eyebrow: 'Step 1 of 2',
        title: 'Review capture',
        onBack: () => Navigator.of(context).maybePop(),
      ),
      bottomBar: _Dock(
        onUse: _saving ? null : () => _use(capture),
        onRetake: _saving
            ? null
            : () {
                controller.retake();
                Navigator.of(context).maybePop();
              },
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(gutter, AxiomSpace.lg, gutter, gutter),
        children: [
          if (_error case final message?)
            StatusBanner(message: message, tone: BannerTone.caution),
          CapturePreview(capture: capture, onDark: false),
          const SizedBox(height: AxiomSpace.lg),
          StatusBanner(
            title: capture.origin.label,
            tone: capture.isSample ? BannerTone.caution : BannerTone.neutral,
            message: capture.isSample
                ? 'This is a stand-in, not a photograph of anything. It is '
                      'kept with the session and labelled as a sample '
                      'wherever it appears.'
                : 'The photo stays on this device unless you choose to send it for visual search.',
          ),
          const SizedBox(height: AxiomSpace.md),
          Text(
            'Cropping and redaction are not built in this version, so the '
            'capture is used exactly as it is.',
            style: t.bodySmall,
          ),
        ],
      ),
    );
  }
}

/// The two decisions, always reachable without scrolling.
class _Dock extends StatelessWidget {
  const _Dock({required this.onUse, required this.onRetake});

  final VoidCallback? onUse;
  final VoidCallback? onRetake;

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
              PrimaryAction(
                label: 'Use this capture',
                expand: true,
                onPressed: onUse,
              ),
              const SizedBox(height: AxiomSpace.sm),
              SecondaryAction(
                label: 'Retake',
                expand: true,
                onPressed: onRetake,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
