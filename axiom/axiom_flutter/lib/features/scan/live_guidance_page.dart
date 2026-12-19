import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
// ignore: deprecated_member_use
import 'dart:ui' as ui;

// ignore: deprecated_member_use
import 'package:flutter/foundation.dart';
// ignore: deprecated_member_use
import 'package:flutter/rendering.dart';
// ignore: deprecated_member_use
import 'package:flutter/services.dart' show TextInputAction;
// ignore: deprecated_member_use
import 'package:flutter/widgets.dart';
import 'package:axiom_client/axiom_client.dart' as api;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../app/tokens.dart';
import '../../core/answers/answer_service.dart';
import '../../core/domain/domain.dart';
import '../../core/live/coach_loop.dart';
import '../../core/live/coaching.dart';
import '../../core/live/credentials.dart';
import '../../core/live/gs1.dart';
import '../../core/live/guidance.dart';
import '../../core/live/live_voice.dart';
import '../../core/live/media/frame_grab.dart';
import '../../core/live/media/screen_share.dart';
import '../../core/live/tracker.dart';
import '../../core/ports/ports.dart';
import '../../core/scan/scan_lookup.dart';
import '../../core/providers.dart';
import '../../shared/widgets/actions.dart';
import '../../shared/widgets/axiom_icons.dart';
import '../../shared/widgets/fields.dart';
import 'guidance_overlay.dart';
import 'scan_result_card.dart';
import '../../app/routes.dart';

/// F21 — live guidance and goal-aware coaching.
///
/// Three layers over one camera, each independent of the next:
///
/// * Labels. The scanner decodes codes, the tracker follows each physical
///   code, and a label is pinned to it. No network, no key, no AI.
/// * Spoken guidance. A Gemini Live session hears the microphone and
///   receives frames from the chosen source about once a second, whether
///   or not a code is in view. It never opens a camera of its own.
/// * Coaching. With a goal set, the app asks the model to check fresh
///   frames and report what it sees; [CoachingController] decides whether
///   the user is on track and what is said.
enum _Source { camera, screen }

class LiveGuidancePage extends ConsumerStatefulWidget {
  const LiveGuidancePage({super.key, this.sessionId});

  /// When present, readings are recorded into that session. When absent,
  /// the first recording creates one.
  final String? sessionId;

  @override
  ConsumerState<LiveGuidancePage> createState() => _LiveGuidancePageState();
}

class _LiveGuidancePageState extends ConsumerState<LiveGuidancePage> {
  final MobileScannerController _scanner = MobileScannerController(
    detectionTimeoutMs: 100,
  );
  final GlobalKey _previewKey = GlobalKey();

  final GuidanceTracker _tracker = GuidanceTracker();
  List<Track> _tracks = const [];
  Size _frame = Size.zero;

  StreamSubscription<BarcodeCapture>? _reads;
  Timer? _sweep;
  Timer? _framePump;
  bool _grabbing = false;
  int _sourceGeneration = 0;
  bool _switchingSource = false;

  late final CoachingController _coach = CoachingController()
    ..addListener(_changed);
  late final LiveVoiceSession _voice = LiveVoiceSession(
    credentials: () => loadLiveCredential(
      gateway: ref.read(assistGatewayProvider),
      developmentKey: ref
          .read(answerServiceProvider)
          .keyFor(AnswerProvider.gemini),
    ),
    tools: coachingTools,
    onToolCall: (name, args) => _loop.handleTool(name, args),
    instruction: liveGuidanceInstruction + coachingInstruction,
  )..status.addListener(_changed);
  late final CoachLoop _loop = CoachLoop(
    coach: _coach,
    voice: _voice,
    grabFrame: _grabCamera,
  );
  final ScreenShare _screen = createScreenShare();
  _Source _source = _Source.camera;
  final TextEditingController _goalText = TextEditingController();

  String? _sessionId;
  String? _notice;
  bool _saving = false;
  bool _continuing = false;

  /// Server answers for codes seen in this app run. Labels never wait for
  /// it.
  ScanLookup get _lookup => ref.read(scanLookupProvider);

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    _sessionId = widget.sessionId;
    _reads = _scanner.barcodes.listen(_onRead, onError: (Object _) {});
    _sweep = Timer.periodic(const Duration(milliseconds: 200), (_) {
      if (!mounted || _tracks.isEmpty) return;
      final next = _tracker.prune(DateTime.now());
      if (next.length != _tracks.length) _setTracks(next);
    });
    // Conversation frames: about one a second from the chosen source while
    // the voice is live. Barcodes play no part in this.
    _framePump = Timer.periodic(const Duration(seconds: 1), (_) async {
      if (_grabbing || _voice.status.value.phase != VoicePhase.live) return;
      if (_voice.holdFrames || _loop.paused) return;
      _grabbing = true;
      final sourceGeneration = _sourceGeneration;
      try {
        final frame = await _loop.grabFrame();
        if (mounted &&
            sourceGeneration == _sourceGeneration &&
            !_loop.paused &&
            !_voice.holdFrames &&
            _voice.status.value.phase == VoicePhase.live &&
            frame != null) {
          _voice.offerFrame(frame.data, mimeType: frame.mimeType);
        }
      } catch (_) {
        if (mounted)
          setState(
            () =>
                _notice = 'The current view could not be captured. Try again.',
          );
      } finally {
        _grabbing = false;
      }
    });
  }

  @override
  void dispose() {
    _sourceGeneration++;
    _framePump?.cancel();
    _sweep?.cancel();
    _reads?.cancel();
    _loop.stop();
    _coach.removeListener(_changed);
    _voice.status.removeListener(_changed);
    _screen.stop();
    _voice.dispose();
    _coach.dispose();
    _goalText.dispose();
    _scanner.dispose();
    super.dispose();
  }

  // --------------------------------------------------------------- frames

  Future<CoachFrame?> _grabCamera() async {
    if (kIsWeb) {
      final data = await grabPreviewFrame();
      return data == null ? null : (data: data, mimeType: 'image/jpeg');
    }
    // The scanner draws into a texture that this boundary can read, so
    // frames come from the same camera session without a second one.
    final boundary =
        _previewKey.currentContext?.findRenderObject()
            as RenderRepaintBoundary?;
    if (boundary == null || !boundary.hasSize || boundary.debugNeedsPaint) {
      return null;
    }
    final ratio = math.min(1.0, 512 / boundary.size.width);
    final image = await boundary.toImage(pixelRatio: ratio);
    try {
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      if (bytes == null) return null;
      return (
        data: base64Encode(bytes.buffer.asUint8List()),
        mimeType: 'image/png',
      );
    } finally {
      image.dispose();
    }
  }

  Future<CoachFrame?> _grabScreen() async {
    final data = _screen.grab();
    return data == null ? null : (data: data, mimeType: 'image/jpeg');
  }

  Future<void> _useSource(_Source source) async {
    if (source == _source || _switchingSource) return;
    _switchingSource = true;
    final generation = ++_sourceGeneration;
    try {
      if (source == _Source.screen) {
        final problem = await _screen.start(
          onEnded: () {
            if (!mounted) return;
            _sourceGeneration++;
            setState(() {
              _source = _Source.camera;
              _notice = 'Screen sharing ended. Back to Camera guidance.';
            });
            _loop.changeSource(_grabCamera);
          },
        );
        if (!mounted || generation != _sourceGeneration) {
          await _screen.stop();
          return;
        }
        if (problem != null) {
          setState(() => _notice = problem);
          return;
        }
        _loop.changeSource(_grabScreen);
      } else {
        await _screen.stop();
        _loop.changeSource(_grabCamera);
      }
      setState(() {
        _source = source;
        _notice = null;
      });
    } finally {
      _switchingSource = false;
    }
  }

  // --------------------------------------------------------------- labels

  void _onRead(BarcodeCapture capture) {
    if (!mounted) return;
    final frame = capture.size;
    final detections = <Detection>[];
    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue;
      if (raw == null || raw.isEmpty) continue;
      detections.add(
        Detection(
          rawValue: raw,
          format: _format(barcode.format),
          bounds: _normalise(barcode.corners, frame),
        ),
      );
    }
    if (frame.width > 0 && frame.height > 0) _frame = frame;
    _setTracks(_tracker.update(detections, DateTime.now()));
    // After the label is up: the server lookup never delays it, and a code
    // already sent in this run is not sent again.
    for (final detection in detections) {
      _lookup.observe(detection.rawValue, detection.format);
    }
  }

  void _setTracks(List<Track> tracks) {
    setState(() => _tracks = tracks);
    _voice.updateReadings(_summary(tracks));
  }

  String _summary(List<Track> tracks) {
    if (tracks.isEmpty) return 'No codes in view.';
    return [
      for (final track in tracks)
        '- ${track.mark.headline}. ${track.mark.detail}. '
            '(${track.mark.basis})',
    ].join('\n');
  }

  Rect? _normalise(List<Offset> corners, Size frame) {
    if (corners.isEmpty || frame.width <= 0 || frame.height <= 0) return null;
    var left = corners.first.dx, right = corners.first.dx;
    var top = corners.first.dy, bottom = corners.first.dy;
    for (final corner in corners) {
      if (corner.dx < left) left = corner.dx;
      if (corner.dx > right) right = corner.dx;
      if (corner.dy < top) top = corner.dy;
      if (corner.dy > bottom) bottom = corner.dy;
    }
    if (right <= left || bottom <= top) return null;
    return Rect.fromLTRB(
      left / frame.width,
      top / frame.height,
      right / frame.width,
      bottom / frame.height,
    );
  }

  bool get _mirrored =>
      !kIsWeb && _scanner.value.cameraDirection == CameraFacing.front;

  // ---------------------------------------------------------------- voice

  Future<void> _start() async {
    _voice.updateReadings(_summary(_tracks));
    await _voice.start();
    _loop.start();
  }

  Future<void> _stop() async {
    _sourceGeneration++;
    _loop.stop();
    await _voice.stop();
    await _screen.stop();
    if (!mounted) return;
    if (_source == _Source.screen) {
      _loop.changeSource(_grabCamera);
      setState(() => _source = _Source.camera);
    }
  }

  void _setGoal() {
    final goal = _goalText.text.trim();
    if (goal.isEmpty) return;
    unawaited(_voice.interruptSpeech());
    _coach.setGoal(goal);
    // No instruction yet: the first check supplies one from what is seen.
    unawaited(_loop.tick());
  }

  void _clearGoal() {
    _coach.clearGoal();
    _voice.holdFrames = false;
    unawaited(_voice.interruptSpeech());
  }

  // ------------------------------------------------------------- record

  Future<void> _record(GuidanceMark mark) async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _notice = null;
    });
    try {
      final repository = ref.read(sessionRepositoryProvider);
      var id = _sessionId;
      var created = false;
      if (id == null) {
        final session = await repository.createSession(title: 'Live guidance');
        id = session.id;
        created = true;
      }
      final session = await repository.session(id);
      final item = EvidenceItem(
        id: 'ev-read-${DateTime.now().microsecondsSinceEpoch}',
        sessionId: id,
        kind: EvidenceKind.observed,
        summary: '${mark.headline}. ${mark.detail}.',
        createdAt: mark.seenAt,
        limitations:
            'Decoded from a ${mark.symbology} code in the camera frame. '
            '${mark.basis} No photograph was kept with this reading.',
      );
      await repository.save(
        session.copyWith(evidence: [...session.evidence, item]),
      );
      if (!mounted) return;
      setState(() {
        _sessionId = id;
        _notice = created
            ? 'Recorded in a new session, "Live guidance".'
            : 'Recorded in this session.';
      });
    } on AxiomFailure catch (error) {
      if (mounted) setState(() => _notice = error.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  // --------------------------------------------------------------- server

  /// Opens an inspection of the scanned unit. Reached only from the button
  /// shown after the user confirmed the observation.
  Future<void> _continueWith(api.EquipmentRecord equipment) async {
    if (_continuing) return;
    setState(() {
      _continuing = true;
      _notice = null;
    });
    try {
      final reference = await ref
          .read(referenceRepositoryProvider)
          .reference(equipment.referenceId);
      final created = await ref
          .read(sessionRepositoryProvider)
          .createSession(
            referenceId: reference.id,
            title: equipment.name,
            prepare: (draft) => draft.copyWith(
              evidence: [
                EvidenceItem(
                  id: 'ev-equipment-${draft.createdAt.microsecondsSinceEpoch}',
                  sessionId: draft.id,
                  kind: EvidenceKind.userConfirmed,
                  summary:
                      'You confirmed the scanned label ${equipment.labelCode}: '
                      '${equipment.name}'
                      '${equipment.revision == null ? '' : ', ${equipment.revision}'}.',
                  createdAt: draft.createdAt,
                  limitations:
                      'Identity comes from the label and ${equipment.source}. '
                      'The physical revision is not verified by sight.',
                  isSample: equipment.isDemo,
                ),
              ],
            ),
          );
      if (!mounted) return;
      await Navigator.of(context).pushNamedAndRemoveUntil(
        AxiomRoutes.session(created.id),
        (route) => route.isFirst,
      );
    } on AxiomFailure catch (error) {
      if (mounted) setState(() => _notice = error.message);
    } catch (_) {
      if (mounted) {
        setState(() => _notice = 'The inspection could not be opened.');
      }
    } finally {
      if (mounted) setState(() => _continuing = false);
    }
  }

  // ---------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    final dark = AxiomTokens.dark;
    final tracks = [..._tracks]
      ..sort((a, b) => a.mark.tone.index.compareTo(b.mark.tone.index));
    final maxPanel = MediaQuery.sizeOf(context).height * 0.58;

    return Container(
      color: dark.colors.surface,
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            key: _previewKey,
            child: MobileScanner(
              controller: _scanner,
              fit: BoxFit.cover,
              errorBuilder: (context, error) => _Unavailable(error: error),
              placeholderBuilder: (context) => const SizedBox.shrink(),
            ),
          ),
          GuidanceOverlay(
            tracks: tracks,
            imageSize: _frame,
            mirrored: _mirrored,
          ),
          SafeArea(
            child: Column(
              children: [
                _TopBar(onClose: () => Navigator.of(context).maybePop()),
                const Spacer(),
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: maxPanel),
                  child: ListenableBuilder(
                    listenable: ref.watch(scanLookupProvider),
                    builder: (context, _) => _Panel(
                      tracks: tracks,
                      voice: _voice.status.value,
                      credentialSource: _voice.credentialSource,
                      coach: _coach,
                      source: _source,
                      paused: _loop.paused,
                      goalText: _goalText,
                      notice: _notice,
                      saving: _saving,
                      onRecord: _record,
                      lookup: _lookup,
                      continuing: _continuing,
                      onContinue: _continueWith,
                      onStart: _start,
                      onStop: _stop,
                      onMute: _voice.setMuted,
                      onPause: () => setState(_loop.pause),
                      onResume: () => setState(_loop.resume),
                      onSetGoal: _setGoal,
                      onClearGoal: _clearGoal,
                      onSource: _useSource,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

CodeFormat _format(BarcodeFormat format) => switch (format) {
  BarcodeFormat.ean13 => CodeFormat.ean13,
  BarcodeFormat.ean8 => CodeFormat.ean8,
  BarcodeFormat.upcA => CodeFormat.upcA,
  BarcodeFormat.upcE => CodeFormat.upcE,
  BarcodeFormat.code128 => CodeFormat.code128,
  BarcodeFormat.dataMatrix => CodeFormat.dataMatrix,
  BarcodeFormat.qrCode => CodeFormat.qr,
  _ => CodeFormat.other,
};

class _TopBar extends StatelessWidget {
  const _TopBar({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final dark = AxiomTokens.dark;
    const inset = (AxiomSpace.touch - 22) / 2;
    final gutter = AxiomSpace.gutter(MediaQuery.sizeOf(context).width);

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: (gutter - inset).clamp(0.0, gutter),
      ),
      child: Row(
        children: [
          IconControl(
            glyph: AxiomGlyph.close,
            semanticLabel: 'Close live guidance',
            onPressed: onClose,
            onDark: true,
          ),
          Expanded(
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AxiomSpace.md,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xA61A1C20),
                  borderRadius: AxiomRadius.pill,
                ),
                child: Text(
                  'LIVE GUIDANCE',
                  style: dark.text.label,
                  maxLines: 1,
                ),
              ),
            ),
          ),
          const SizedBox(width: AxiomSpace.touch),
        ],
      ),
    );
  }
}

/// Under the preview: spoken guidance controls and state, then the
/// readings in words, including when there are none.

/// Under the preview: voice state and controls, coaching, then readings.
class _Panel extends StatelessWidget {
  const _Panel({
    required this.tracks,
    required this.voice,
    required this.credentialSource,
    required this.coach,
    required this.source,
    required this.paused,
    required this.goalText,
    required this.notice,
    required this.saving,
    required this.onRecord,
    required this.lookup,
    required this.continuing,
    required this.onContinue,
    required this.onStart,
    required this.onStop,
    required this.onMute,
    required this.onPause,
    required this.onResume,
    required this.onSetGoal,
    required this.onClearGoal,
    required this.onSource,
  });

  final List<Track> tracks;
  final VoiceStatus voice;
  final String? credentialSource;
  final CoachingController coach;
  final _Source source;
  final bool paused;
  final TextEditingController goalText;
  final String? notice;
  final bool saving;
  final void Function(GuidanceMark mark) onRecord;
  final ScanLookup lookup;
  final bool continuing;
  final void Function(api.EquipmentRecord equipment) onContinue;
  final VoidCallback onStart;
  final VoidCallback onStop;
  final ValueChanged<bool> onMute;
  final VoidCallback onPause;
  final VoidCallback onResume;
  final VoidCallback onSetGoal;
  final VoidCallback onClearGoal;
  final ValueChanged<_Source> onSource;

  @override
  Widget build(BuildContext context) {
    final dark = AxiomTokens.dark;
    final gutter = AxiomSpace.gutter(MediaQuery.sizeOf(context).width);
    final unplaced = tracks.where((t) => t.bounds == null).toList();

    return AxiomAppTheme(
      tokens: dark,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xF2101216),
          borderRadius: AxiomRadius.sheet,
          border: Border(top: BorderSide(color: dark.colors.line)),
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(gutter, AxiomSpace.lg, gutter, gutter),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _VoiceBar(
                status: voice,
                credentialSource: credentialSource,
                source: source,
                paused: paused,
                onStart: onStart,
                onStop: onStop,
                onMute: onMute,
                onPause: onPause,
                onResume: onResume,
              ),
              const SizedBox(height: AxiomSpace.md),
              _CoachCard(
                coach: coach,
                source: source,
                live: voice.phase == VoicePhase.live,
                goalText: goalText,
                onSetGoal: onSetGoal,
                onClearGoal: onClearGoal,
                onSource: onSource,
              ),
              const SizedBox(height: AxiomSpace.md),
              if (tracks.isEmpty) ...[
                Text('No code in view', style: dark.text.label),
                const SizedBox(height: 4),
                Text(
                  'Labels appear on barcodes by themselves, with or without '
                  'spoken guidance.',
                  style: dark.text.bodySmall,
                ),
              ] else ...[
                Text(
                  tracks.length == 1 ? 'READING' : '${tracks.length} READINGS',
                  style: dark.text.label,
                ),
                const SizedBox(height: AxiomSpace.sm),
                for (final track
                    in unplaced.isEmpty ? tracks.take(1) : unplaced)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AxiomSpace.sm),
                    child: MarkLabel(mark: track.mark, compact: true),
                  ),
                ...() {
                  final first = tracks.first.mark;
                  final format = CodeFormat.values.firstWhere(
                    (f) => f.label == first.symbology,
                    orElse: () => CodeFormat.other,
                  );
                  final entry = lookup.entryFor(first.rawValue, format);
                  if (entry == null) return const <Widget>[];
                  return [
                    ScanResultCard(
                      entry: entry,
                      continuing: continuing,
                      onConfirm: () => lookup.confirm(entry),
                      onRetry: () => lookup.retry(entry),
                      onContinue: onContinue,
                    ),
                    const SizedBox(height: AxiomSpace.sm),
                  ];
                }(),
                SecondaryAction(
                  label: saving ? 'Recording' : 'Record this reading',
                  expand: true,
                  onPressed: saving ? null : () => onRecord(tracks.first.mark),
                ),
              ],
              if (notice != null) ...[
                const SizedBox(height: AxiomSpace.sm),
                Text(notice!, style: dark.text.bodySmall),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _CoachCard extends StatelessWidget {
  const _CoachCard({
    required this.coach,
    required this.source,
    required this.live,
    required this.goalText,
    required this.onSetGoal,
    required this.onClearGoal,
    required this.onSource,
  });

  final CoachingController coach;
  final _Source source;
  final bool live;
  final TextEditingController goalText;
  final VoidCallback onSetGoal;
  final VoidCallback onClearGoal;
  final ValueChanged<_Source> onSource;

  @override
  Widget build(BuildContext context) {
    final dark = AxiomTokens.dark;
    final c = dark.colors;
    final status = coach.status;
    final tone = switch (status) {
      CoachStatus.completed || CoachStatus.onTrack => c.success,
      CoachStatus.wrongAction => c.danger,
      CoachStatus.insufficientView => c.caution,
      _ => c.inkFaint,
    };
    final latest = coach.latest;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                source == _Source.camera
                    ? 'CAMERA GUIDANCE'
                    : 'SCREEN GUIDANCE',
                style: dark.text.label,
              ),
            ),
            TextAction(
              label: source == _Source.camera ? 'Share a screen' : 'Use camera',
              onPressed: source == _Source.camera
                  ? (screenShareSupported
                        ? () => onSource(_Source.screen)
                        : null)
                  : () => onSource(_Source.camera),
              flushEnd: true,
            ),
          ],
        ),
        Text(
          source == _Source.camera
              ? 'Point this camera at the screen of a second device.'
              : 'AXIOM sees only the screen or window you picked.',
          style: dark.text.bodySmall,
        ),
        if (source == _Source.camera && !screenShareSupported)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(screenShareLimitation, style: dark.text.bodySmall),
          ),
        const SizedBox(height: AxiomSpace.sm),
        if (coach.goal == null) ...[
          AxiomTextField(
            controller: goalText,
            hint: 'Goal, e.g. open WhatsApp',
            semanticLabel: 'Coaching goal',
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => onSetGoal(),
          ),
          const SizedBox(height: AxiomSpace.xs),
          Row(
            children: [
              Expanded(
                child: Text(
                  live
                      ? 'Type a goal, or say “Guide me to …”.'
                      : 'Start spoken guidance to be coached.',
                  style: dark.text.bodySmall,
                ),
              ),
              TextAction(
                label: 'Set goal',
                onPressed: live ? onSetGoal : null,
                flushEnd: true,
              ),
            ],
          ),
        ] else ...[
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: tone, shape: BoxShape.circle),
              ),
              const SizedBox(width: AxiomSpace.sm),
              Expanded(
                child: Text(
                  '${status.label} · ${coach.goal}',
                  style: dark.text.titleMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              TextAction(
                label: 'Clear',
                onPressed: onClearGoal,
                flushEnd: true,
              ),
            ],
          ),
          if (coach.instruction != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text('Step: ${coach.instruction}', style: dark.text.body),
            ),
          if (coach.expected != null)
            Text('Expect: ${coach.expected}', style: dark.text.bodySmall),
          if (latest != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'Seen in frame ${latest.frameId} '
                '(${_clock(latest.frameAt)}): '
                '${latest.observation.screen.isEmpty ? 'no description' : latest.observation.screen}',
                style: dark.text.bodySmall,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
      ],
    );
  }

  String _clock(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:'
      '${t.minute.toString().padLeft(2, '0')}:'
      '${t.second.toString().padLeft(2, '0')}';
}

class _VoiceBar extends StatelessWidget {
  const _VoiceBar({
    required this.status,
    required this.credentialSource,
    required this.source,
    required this.paused,
    required this.onStart,
    required this.onStop,
    required this.onMute,
    required this.onPause,
    required this.onResume,
  });

  final VoiceStatus status;
  final String? credentialSource;
  final _Source source;
  final bool paused;
  final VoidCallback onStart;
  final VoidCallback onStop;
  final ValueChanged<bool> onMute;
  final VoidCallback onPause;
  final VoidCallback onResume;

  @override
  Widget build(BuildContext context) {
    final dark = AxiomTokens.dark;
    final (dot, label) = switch (status.phase) {
      VoicePhase.unconfigured || VoicePhase.idle => (
        dark.colors.inkFaint,
        'Spoken guidance off',
      ),
      VoicePhase.connecting => (dark.colors.caution, 'Connecting'),
      VoicePhase.reconnecting => (dark.colors.caution, 'Reconnecting'),
      VoicePhase.live =>
        paused
            ? (dark.colors.caution, 'Paused — nothing is being sent')
            : status.muted
            ? (dark.colors.caution, 'Microphone muted')
            : status.speaking
            ? (dark.colors.success, 'AXIOM is speaking')
            : (dark.colors.success, 'Listening'),
      VoicePhase.error => (dark.colors.danger, 'Spoken guidance stopped'),
    };
    final active = status.isActive;
    final sharing = status.phase == VoicePhase.live && !paused;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
            ),
            const SizedBox(width: AxiomSpace.sm),
            Expanded(
              child: Text(
                label,
                style: dark.text.titleMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (active)
              TextAction(label: 'Stop', onPressed: onStop, flushEnd: true)
            else
              TextAction(label: 'Start', onPressed: onStart, flushEnd: true),
          ],
        ),
        if (sharing)
          Text(
            source == _Source.camera
                ? 'Sending camera frames (about 1 a second) and '
                      '${status.muted ? 'no audio' : 'your microphone'} to '
                      'Google Gemini · ${credentialSource ?? ''}'
                : 'Sending your shared screen and '
                      '${status.muted ? 'no audio' : 'your microphone'} to '
                      'Google Gemini · ${credentialSource ?? ''}',
            style: dark.text.bodySmall,
          ),
        if (status.phase == VoicePhase.live)
          Row(
            children: [
              TextAction(
                label: status.muted ? 'Unmute' : 'Mute',
                onPressed: () => onMute(!status.muted),
              ),
              const SizedBox(width: AxiomSpace.md),
              TextAction(
                label: paused ? 'Resume' : 'Pause',
                onPressed: paused ? onResume : onPause,
              ),
            ],
          ),
        if (status.caption.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              status.caption,
              style: dark.text.body,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        if (status.message != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(status.message!, style: dark.text.bodySmall),
          ),
      ],
    );
  }
}

class _Unavailable extends StatelessWidget {
  const _Unavailable({required this.error});

  final MobileScannerException error;

  @override
  Widget build(BuildContext context) {
    final dark = AxiomTokens.dark;
    final reason = switch (error.errorCode) {
      MobileScannerErrorCode.permissionDenied =>
        'The camera was not allowed. Allow it in the browser or phone '
            'settings, then open this again.',
      MobileScannerErrorCode.unsupported =>
        'This device or browser has no camera AXIOM can use. On a computer, '
            'the page must be opened from localhost or https.',
      _ => 'The camera could not start here.',
    };

    return Container(
      color: dark.colors.surface,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(AxiomSpace.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AxiomIcon(
            AxiomGlyph.camera,
            size: 28,
            color: dark.colors.inkFaint,
            strokeWidth: 1.4,
          ),
          const SizedBox(height: AxiomSpace.md),
          Text(
            'No live camera here',
            style: dark.text.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AxiomSpace.xs),
          Text(reason, style: dark.text.bodySmall, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
