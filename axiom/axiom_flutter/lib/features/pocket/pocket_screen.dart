import 'dart:math' as math;

import 'package:axiom_client/axiom_client.dart';
import 'package:flutter/foundation.dart';
// Serverpod's sign-in UI uses Flutter Material.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import '../../services/access_service.dart';
import 'pocket_state.dart';

const _ink = Color(0xff101216);
const _muted = Color(0xff4e535a);
const _accent = Color(0xff315d87);
const _paper = Color(0xfff2f0eb);

class PocketScreen extends ConsumerStatefulWidget {
  const PocketScreen({super.key});

  @override
  ConsumerState<PocketScreen> createState() => _PocketScreenState();
}

class _PocketScreenState extends ConsumerState<PocketScreen>
    with WidgetsBindingObserver {
  static bool get _supportsMotion =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      ref.read(pocketRunProvider.notifier).interrupt();
    }
  }

  @override
  Widget build(BuildContext context) {
    final client = ref.watch(serverpodClientProvider);
    final run = ref.watch(pocketRunProvider);
    final controller = ref.read(pocketRunProvider.notifier);
    final scores = ref.watch(scoreboardProvider);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: _paper,
        title: const Text(
          'AXIOM / POCKET LAB',
          style: TextStyle(
            fontSize: 13,
            letterSpacing: 2,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          ValueListenableBuilder(
            valueListenable: client.auth.authInfoListenable,
            builder: (context, value, child) => client.auth.isAuthenticated
                ? TextButton(
                    onPressed: run.phase == RunPhase.saving
                        ? null
                        : () async {
                            controller.interrupt();
                            try {
                              await client.auth.signOutDevice();
                            } catch (_) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Could not sign out. Try again.',
                                    ),
                                  ),
                                );
                              }
                            }
                          },
                    child: const Text('Sign out'),
                  )
                : const SizedBox.shrink(),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 25, 22, 48),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Follow the tilt.',
                      style: TextStyle(
                        fontFamily: 'Archivo',
                        fontSize: 54,
                        letterSpacing: -2.8,
                        fontWeight: FontWeight.w800,
                        height: .97,
                        color: _ink,
                      ),
                    ),
                    const SizedBox(height: 17),
                    Text(
                      _supportsMotion
                          ? 'Hold your phone upright in portrait. Tilt left and right to meet four targets in eight seconds.'
                          : 'On a phone, tilt to match four targets in eight seconds. Watch the shared rankings here.',
                      style: const TextStyle(
                        fontSize: 15,
                        height: 1.5,
                        color: _muted,
                      ),
                    ),
                    const SizedBox(height: 26),
                    _TiltPanel(run: run),
                    const SizedBox(height: 18),
                    if (_supportsMotion)
                      ValueListenableBuilder(
                        valueListenable: client.auth.authInfoListenable,
                        builder: (context, value, child) =>
                            client.auth.isAuthenticated
                            ? _PlayControls(run: run, controller: controller)
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Sign in to start a ranked run.'),
                                  const SizedBox(height: 8),
                                  FilledButton(
                                    onPressed: () => Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) => Scaffold(
                                          appBar: AppBar(
                                            title: const Text(
                                              'Pocket Lab account',
                                            ),
                                          ),
                                          body: SafeArea(
                                            child: Center(
                                              child: SingleChildScrollView(
                                                padding: const EdgeInsets.all(
                                                  20,
                                                ),
                                                child: SignInWidget(
                                                  client: client,
                                                  onAuthenticated: () =>
                                                      Navigator.of(
                                                        context,
                                                        rootNavigator: true,
                                                      ).pop(),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    child: const Text(
                                      'Sign in or create an account',
                                    ),
                                  ),
                                ],
                              ),
                      )
                    else
                      const Text(
                        'Ranked runs require the native app on a phone with an accelerometer.',
                        style: TextStyle(color: _muted),
                      ),
                    const SizedBox(height: 12),
                    const Text(
                      'Only tilt readings from the eight-second run are sent for scoring. Your score and run number appear on the board.',
                      style: TextStyle(
                        color: _muted,
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 34),
                    _Scoreboard(
                      scores: scores,
                      onRefresh: () => ref.invalidate(scoreboardProvider),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlayControls extends StatelessWidget {
  const _PlayControls({required this.run, required this.controller});
  final RunState run;
  final PocketRun controller;

  @override
  Widget build(BuildContext context) {
    final label = switch (run.phase) {
      RunPhase.connecting => 'Checking motion and connection…',
      RunPhase.playing => 'Stop run',
      RunPhase.saving => 'Saving score…',
      RunPhase.failed when run.canRetrySave => 'Retry save',
      RunPhase.saved => 'Start another run',
      _ => 'Start ranked run',
    };
    final busy =
        run.phase == RunPhase.connecting || run.phase == RunPhase.saving;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FilledButton(
          onPressed: busy
              ? null
              : run.phase == RunPhase.playing
              ? controller.interrupt
              : run.canRetrySave
              ? controller.save
              : controller.start,
          child: Text(label),
        ),
        if (run.message case final message?)
          Semantics(
            liveRegion: true,
            child: Text(message, style: const TextStyle(color: _muted)),
          ),
        if (run.result case final result?)
          Semantics(
            liveRegion: true,
            child: Text('Run ${result.runId} saved to the shared board.'),
          ),
      ],
    );
  }
}

class _TiltPanel extends StatelessWidget {
  const _TiltPanel({required this.run});
  final RunState run;

  @override
  Widget build(BuildContext context) {
    final playing = run.phase == RunPhase.playing;
    final readout = run.result == null
        ? playing
              ? (run.target > 0
                    ? 'RIGHT'
                    : run.target < 0
                    ? 'LEFT'
                    : 'CENTRE')
              : 'TILT CHALLENGE'
        : '${run.result!.points} / 1000';
    return ColoredBox(
      color: _ink,
      child: Padding(
        padding: const EdgeInsets.all(23),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              label: playing ? 'Tilt target' : 'Tilt challenge',
              child: Text(
                readout,
                style: const TextStyle(
                  color: _paper,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            SizedBox(
              height: 126,
              child: CustomPaint(
                painter: _GaugePainter(run.position, run.target),
              ),
            ),
            LinearProgressIndicator(
              value: run.progress,
              minHeight: 2,
              backgroundColor: const Color(0xff454c55),
              color: const Color(0xff99c5ec),
              semanticsLabel: 'Run progress',
            ),
          ],
        ),
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  const _GaugePainter(this.position, this.target);
  final int position;
  final int target;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = Offset(size.width / 2, size.height * .55);
    final radius = math.min(size.width / 2 - 10, 155.0);
    if (radius <= 0) return;
    final rule = Paint()
      ..color = const Color(0xff545b63)
      ..strokeWidth = 1;
    canvas.drawLine(
      centre.translate(-radius, 0),
      centre.translate(radius, 0),
      rule,
    );
    for (var tick = -5; tick <= 5; tick++) {
      final x = centre.dx + radius * tick / 5;
      final length = tick == 0 ? 12.0 : 6.0;
      canvas.drawLine(
        Offset(x, centre.dy - length),
        Offset(x, centre.dy + length),
        rule,
      );
    }
    final marker = centre.translate(radius * (target / 55).clamp(-1.0, 1.0), 0);
    canvas.drawCircle(
      marker,
      15,
      Paint()
        ..color = const Color(0xff99c5ec)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    final blade = centre.translate(
      radius * (position / 55).clamp(-1.0, 1.0),
      0,
    );
    canvas.save();
    canvas.translate(blade.dx, blade.dy);
    canvas.rotate(position * math.pi / 220);
    final metal = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0xff505b6a),
          Color(0xffecf0f5),
          Color(0xff8493a4),
        ],
      ).createShader(const Rect.fromLTWH(-21, -28, 42, 56));
    final ribbon = Path()
      ..moveTo(-17, 24)
      ..quadraticBezierTo(5, 4, -9, -29)
      ..lineTo(10, -25)
      ..quadraticBezierTo(24, 3, 1, 24)
      ..close();
    canvas.drawPath(ribbon, metal);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GaugePainter oldDelegate) =>
      position != oldDelegate.position || target != oldDelegate.target;
}

class _Scoreboard extends StatelessWidget {
  const _Scoreboard({required this.scores, required this.onRefresh});
  final AsyncValue<List<MotionStanding>> scores;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Shared rankings',
                style: TextStyle(
                  fontFamily: 'Archivo',
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: _ink,
                ),
              ),
            ),
            IconButton(
              onPressed: onRefresh,
              tooltip: 'Refresh rankings',
              icon: const Icon(Icons.refresh, color: _accent),
            ),
          ],
        ),
        const Divider(),
        scores.when(
          loading: () => const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: LinearProgressIndicator(semanticsLabel: 'Loading rankings'),
          ),
          error: (error, stack) =>
              const Text('Rankings are unavailable. Refresh to try again.'),
          data: (rows) => rows.isEmpty
              ? const Text('No runs have been recorded yet.')
              : Column(
                  children: [
                    for (final (rank, row) in rows.indexed)
                      ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: Text((rank + 1).toString().padLeft(2, '0')),
                        title: Text(
                          'Run ${row.runId.toString().padLeft(3, '0')}',
                        ),
                        trailing: Text('${row.points} pts'),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}
