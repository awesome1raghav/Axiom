import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/routes.dart';
import '../../app/tokens.dart';
import '../../core/domain/domain.dart';
import '../../core/ports/ports.dart';
import '../../core/providers.dart';
import '../../shared/widgets/actions.dart';
import '../../shared/widgets/axiom_icons.dart';
import '../../shared/widgets/axiom_scaffold.dart';
import '../../shared/widgets/capture.dart';
import '../../shared/widgets/sheets.dart';
import '../../shared/widgets/states.dart';
import 'scan_state.dart';

/// F02 — Scan.
///
/// Dark, full-bleed and single-purpose. Where a camera exists this is its
/// preview; where none does, the screen says so and offers the two things
/// that genuinely work instead. It never draws a bounding box or a
/// recognition label, because nothing here recognises anything.
class ScanPage extends ConsumerStatefulWidget {
  const ScanPage({super.key, this.sessionId});

  final String? sessionId;

  @override
  ConsumerState<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends ConsumerState<ScanPage>
    with WidgetsBindingObserver {
  late final ScanController _controller;

  @override
  void initState() {
    super.initState();
    _controller = ref.read(scanControllerProvider.notifier);
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _controller.begin();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    scheduleMicrotask(_controller.reset);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted || state == AppLifecycleState.resumed) return;
    if (ref.read(scanControllerProvider).phase == ScanPhase.live) {
      _controller.suspend();
    }
  }

  Future<void> _toReview() async {
    await Navigator.of(context).pushNamed(
      AxiomRoutes.scanReview,
      arguments: widget.sessionId,
    );
    if (mounted &&
        ref.read(scanControllerProvider).phase == ScanPhase.captured) {
      _controller.retake();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(scanControllerProvider);
    final controller = ref.read(scanControllerProvider.notifier);
    final camera = ref.watch(capturePortProvider);
    final c = AxiomTokens.dark.colors;
    final t = AxiomTokens.dark.text;

    ref.listen(scanControllerProvider, (previous, next) {
      if (next.phase == ScanPhase.captured && previous?.phase != next.phase) {
        unawaited(_toReview());
      }
    });

    return AxiomScaffold(
      immersive: true,
      topBar: AxiomTopBar(
        showDivider: false,
        title: 'Scan',
        onBack: () {
          Navigator.of(context).maybePop();
        },
      ),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(AxiomSpace.xl),
          child: switch (state.phase) {
            ScanPhase.initializing => const LoadingState(
              label: 'Starting the camera',
            ),
            ScanPhase.explain => _Explain(
              message: state.message,
              onAllow: controller.requestPermission,
              onSample: () => controller.capture(useSample: true),
            ),
            ScanPhase.live => Column(
              children: [
                Expanded(
                  child: Center(
                    child: CaptureFrame(
                      label: 'Keep the object inside the frame.',
                      preview: camera is LiveCapturePort
                          ? camera.preview()
                          : null,
                    ),
                  ),
                ),
                _Dock(
                  onCapture: controller.capture,
                  onSample: () => controller.capture(useSample: true),
                  // Replacing this route closes its camera before the live
                  // screen opens its own, so two sessions never compete.
                  onLive: () => Navigator.of(context).pushReplacementNamed(
                    AxiomRoutes.scanLive,
                    arguments: widget.sessionId,
                  ),
                ),
              ],
            ),
            ScanPhase.captured => const LoadingState(label: 'Holding frame'),
            ScanPhase.denied ||
            ScanPhase.unavailable ||
            ScanPhase.error => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AxiomIcon(
                            AxiomGlyph.camera,
                            size: 28,
                            color: c.inkMuted,
                            strokeWidth: 1.4,
                          ),
                          const SizedBox(height: AxiomSpace.lg),
                          Text(
                            state.phase == ScanPhase.denied
                                ? 'The camera is not allowed'
                                : 'No camera here',
                            style: t.titleLarge.copyWith(color: c.ink),
                          ),
                          const SizedBox(height: AxiomSpace.sm),
                          Text(
                            state.message ??
                                'Nothing can be photographed in this build.',
                            style: t.bodyMuted,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                _Alternatives(
                  onSample: () => controller.capture(useSample: true),
                  onRetry: camera is LiveCapturePort
                      ? controller.requestPermission
                      : null,
                  onLibrary: () {
                    Navigator.of(context).pushReplacementNamed(
                      AxiomRoutes.library,
                    );
                  },
                ),
              ],
            ),
          },
        ),
      ),
    );
  }
}

class _Explain extends StatelessWidget {
  const _Explain({required this.onAllow, required this.onSample, this.message});

  final VoidCallback onAllow;
  final VoidCallback onSample;
  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: AxiomAppTheme(
          tokens: AxiomTokens.dark,
          child: PermissionPanel(
            title: 'Use the camera?',
            purpose:
                message ??
                'AXIOM photographs what is in front of you so you can ask '
                    'about it and keep a record of what you saw.',
            dataHandling:
                'Photos stay on this device until you close AXIOM. '
                'You can review or retake the photo before keeping it.',
            state: CapabilityState.needsPermission,
            actionLabel: 'Allow the camera',
            onAction: onAllow,
            onDecline: onSample,
            declineLabel: 'Use a sample capture',
          ),
        ),
      ),
    );
  }
}

class _Dock extends StatelessWidget {
  const _Dock({
    required this.onCapture,
    required this.onSample,
    required this.onLive,
  });

  final VoidCallback onCapture;
  final VoidCallback onSample;
  final VoidCallback onLive;

  @override
  Widget build(BuildContext context) {
    final c = AxiomTokens.dark.colors;
    return Column(
      children: [
        AxiomInteractiveShutter(onPressed: onCapture, color: c.ink),
        const SizedBox(height: AxiomSpace.md),
        AxiomAppTheme(
          tokens: AxiomTokens.dark,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextAction(label: 'Use a sample capture', onPressed: onSample),
              const SizedBox(width: AxiomSpace.md),
              TextAction(label: 'Live guidance', onPressed: onLive),
            ],
          ),
        ),
      ],
    );
  }
}

class _Alternatives extends StatelessWidget {
  const _Alternatives({
    required this.onSample,
    required this.onLibrary,
    this.onRetry,
  });

  final VoidCallback onSample;
  final VoidCallback onLibrary;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return AxiomAppTheme(
      tokens: AxiomTokens.dark,
      child: Column(
        children: [
          if (onRetry != null) ...[
            SecondaryAction(
              label: 'Try the camera again',
              expand: true,
              onPressed: onRetry,
            ),
            const SizedBox(height: AxiomSpace.sm),
          ],
          PrimaryAction(
            label: 'Continue with a sample capture',
            expand: true,
            glyph: AxiomGlyph.forward,
            onPressed: onSample,
          ),
          const SizedBox(height: AxiomSpace.sm),
          SecondaryAction(
            label: 'Choose the object from the library',
            expand: true,
            onPressed: onLibrary,
          ),
        ],
      ),
    );
  }
}

/// The shutter: a ring and a disc, 72 dp, nothing else.
class AxiomInteractiveShutter extends StatelessWidget {
  const AxiomInteractiveShutter({
    super.key,
    required this.onPressed,
    required this.color,
  });

  final VoidCallback onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Take a photograph',
      child: GestureDetector(
        onTap: onPressed,
        child: Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 2),
          ),
          child: Padding(
            padding: const EdgeInsets.all(5),
            child: DecoratedBox(
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
          ),
        ),
      ),
    );
  }
}
