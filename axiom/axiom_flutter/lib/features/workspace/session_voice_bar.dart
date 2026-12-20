import 'dart:async';

import 'package:axiom_client/axiom_client.dart' as api;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/tokens.dart';
import '../../core/answers/answer_service.dart';
import '../../core/domain/domain.dart';
import '../../core/live/credentials.dart';
import '../../core/live/live_voice.dart';
import '../../core/providers.dart';
import '../../core/voice/session_voice_tools.dart';
import '../../shared/widgets/actions.dart';

/// Push-to-talk voice for one inspection session. The microphone is muted
/// except while the button is held. Tool results are shown on screen as
/// well as spoken, so the stored evidence can be read, not only heard.
class SessionVoiceBar extends ConsumerStatefulWidget {
  const SessionVoiceBar({
    super.key,
    required this.parts,
    required this.sources,
    required this.selectedId,
    required this.onShowPart,
    this.sessionFactory,
  });

  final List<ComponentRef> parts;
  final List<SourceReference> sources;
  final String? selectedId;
  final ValueChanged<ComponentRef> onShowPart;

  /// Tests replace the Live session.
  final LiveVoiceSession Function(SessionVoiceTools tools)? sessionFactory;

  @override
  ConsumerState<SessionVoiceBar> createState() => _SessionVoiceBarState();
}

class _SessionVoiceBarState extends ConsumerState<SessionVoiceBar> {
  LiveVoiceSession? _voice;
  api.LotExpiryAnswer? _lots;
  String? _shown;
  bool _holding = false;

  late final SessionVoiceTools _tools = SessionVoiceTools(
    lots: ref.read(lotsGatewayProvider),
    parts: () => widget.parts,
    sources: () => widget.sources,
    selectedId: () => widget.selectedId,
    onShowPart: (part) {
      widget.onShowPart(part);
      if (mounted) setState(() => _shown = part.name);
    },
    onLotAnswer: (answer) {
      if (mounted) setState(() => _lots = answer);
    },
  );

  LiveVoiceSession _create() =>
      widget.sessionFactory?.call(_tools) ??
      LiveVoiceSession(
        credentials: () => loadLiveCredential(
          gateway: ref.read(assistGatewayProvider),
          developmentKey: ref
              .read(answerServiceProvider)
              .keyFor(AnswerProvider.gemini),
        ),
        tools: sessionVoiceTools,
        onToolCall: _tools.handle,
        instruction: sessionVoiceInstruction(widget.parts),
      );

  void _changed() {
    if (mounted) setState(() {});
  }

  Future<void> _start() async {
    final voice = _voice ??= _create()..status.addListener(_changed);
    voice.setMuted(true);
    await voice.start();
  }

  Future<void> _stop() async {
    await _voice?.stop();
    _voice?.setMuted(true);
    if (mounted) setState(() => _holding = false);
  }

  void _press() {
    final voice = _voice;
    if (voice == null || voice.status.value.phase != VoicePhase.live) return;
    unawaited(voice.interruptSpeech());
    voice.setMuted(false);
    setState(() => _holding = true);
  }

  void _release() {
    final voice = _voice;
    if (voice == null || !_holding) return;
    voice
      ..setMuted(true)
      ..endUserTurn();
    setState(() => _holding = false);
  }

  @override
  void dispose() {
    final voice = _voice;
    if (voice != null) {
      voice.status.removeListener(_changed);
      unawaited(voice.stop());
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    final t = context.ax.text;
    final status = _voice?.status.value;
    final phase = status?.phase ?? VoicePhase.idle;
    final live = phase == VoicePhase.live;
    final busy =
        phase == VoicePhase.connecting || phase == VoicePhase.reconnecting;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AxiomSpace.md,
        vertical: AxiomSpace.xs,
      ),
      decoration: BoxDecoration(
        color: c.surfaceRaised,
        borderRadius: AxiomRadius.card,
        border: Border.all(color: _holding ? c.accent : c.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  switch (phase) {
                    VoicePhase.live =>
                      _holding ? 'LISTENING — release to send' : 'VOICE READY',
                    VoicePhase.connecting => 'CONNECTING VOICE',
                    VoicePhase.reconnecting => 'RECONNECTING VOICE',
                    VoicePhase.error => 'VOICE STOPPED',
                    _ => 'VOICE · ASK ABOUT LOTS OR PARTS',
                  },
                  style: t.label.copyWith(
                    color: phase == VoicePhase.error ? c.danger : c.inkMuted,
                  ),
                ),
              ),
              if (live || busy)
                TextAction(label: 'Stop voice', onPressed: _stop)
              else
                TextAction(label: 'Start voice', onPressed: _start),
            ],
          ),
          if (status?.message != null) ...[
            const SizedBox(height: AxiomSpace.xs),
            Text(
              status!.message!,
              style: t.bodySmall.copyWith(color: c.inkMuted),
            ),
          ],
          if (live && !_holding && (status?.heard.isEmpty ?? true)) ...[
            const SizedBox(height: AxiomSpace.xs),
            Text(
              'Try "Which lot expires first?" or "Show what the coupling '
              'connects to." The microphone only listens while you hold the '
              'button.',
              style: t.bodySmall.copyWith(color: c.inkMuted),
            ),
          ],
          if (live) ...[
            const SizedBox(height: AxiomSpace.sm),
            Semantics(
              button: true,
              label: 'Hold to talk',
              child: Listener(
                onPointerDown: (_) => _press(),
                onPointerUp: (_) => _release(),
                onPointerCancel: (_) => _release(),
                child: Container(
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _holding ? c.accent : c.surfaceSunken,
                    borderRadius: AxiomRadius.card,
                  ),
                  child: Text(
                    _holding ? 'Listening…' : 'Hold to talk',
                    style: t.action.copyWith(
                      color: _holding ? c.surface : c.ink,
                    ),
                  ),
                ),
              ),
            ),
          ],
          if (status != null && status.heard.isNotEmpty) ...[
            const SizedBox(height: AxiomSpace.sm),
            Text(
              'You: ${status.heard}',
              style: t.bodySmall.copyWith(color: c.inkMuted),
            ),
          ],
          if (status != null && status.caption.isNotEmpty) ...[
            const SizedBox(height: AxiomSpace.xs),
            Text('AXIOM: ${status.caption}', style: t.body),
          ],
          if (_shown != null) ...[
            const SizedBox(height: AxiomSpace.sm),
            Text(
              'Showing $_shown and its documented connections in 3D.',
              style: t.bodySmall.copyWith(color: c.accent),
            ),
          ],
          if (_lots != null) ...[
            const SizedBox(height: AxiomSpace.sm),
            Text(
              'STORED LOT RECORDS',
              style: t.label.copyWith(color: c.inkMuted),
            ),
            const SizedBox(height: AxiomSpace.xs),
            Text(_lots!.statement, style: t.bodySmall),
            for (final e in _lots!.entries)
              Text(
                '${e.lotCode ?? 'Lot unknown'} · ${e.date}'
                '${e.precision == 'month' ? ' (month only)' : ''} · '
                '${e.detail}',
                style: t.bodySmall.copyWith(color: c.inkMuted),
              ),
            for (final issue in _lots!.issues)
              Text(issue, style: t.bodySmall.copyWith(color: c.caution)),
          ],
        ],
      ),
    );
  }
}
