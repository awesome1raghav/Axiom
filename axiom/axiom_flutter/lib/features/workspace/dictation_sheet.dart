import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../app/tokens.dart';
import '../../core/media/dictation.dart';
import '../../shared/widgets/actions.dart';
import '../../shared/widgets/states.dart';
import 'workspace_sheets.dart';

class DictationSheet extends StatefulWidget {
  const DictationSheet({super.key, required this.dictation});

  final Dictation? dictation;

  @override
  State<DictationSheet> createState() => _DictationSheetState();
}

class _DictationSheetState extends State<DictationSheet>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final dictation = widget.dictation;
    if (dictation == null || state == AppLifecycleState.resumed) return;
    if (dictation.phase == DictationPhase.listening ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      unawaited(dictation.cancel(clear: false));
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(widget.dictation?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dictation = widget.dictation;
    if (dictation == null) {
      return const WorkspaceSheet(
        title: 'Ask by voice',
        children: [
          StatusBanner(
            message:
                'Dictation is unavailable here. You can type your question.',
          ),
        ],
      );
    }
    return PopScope<String>(
      onPopInvokedWithResult: (popped, _) {
        if (popped) unawaited(dictation.cancel());
      },
      child: ListenableBuilder(
        listenable: dictation,
        builder: (context, _) {
          final t = context.ax.text;
          final text = dictation.text.trim();
          final status = switch (dictation.phase) {
            DictationPhase.opening => 'Waiting for microphone access',
            DictationPhase.listening => 'Listening',
            DictationPhase.finishing => 'Finishing transcription',
            DictationPhase.idle =>
              text.isEmpty ? 'Ready to dictate' : 'Review your transcript',
          };
          return WorkspaceSheet(
            title: 'Ask by voice',
            children: [
              Text(
                'Your device or browser handles speech recognition and may process audio online. '
                'AXIOM uses the text you choose to add.',
                style: t.bodyMuted,
              ),
              const SizedBox(height: AxiomSpace.lg),
              Semantics(liveRegion: true, child: Text(status, style: t.label)),
              if (text.isNotEmpty) ...[
                const SizedBox(height: AxiomSpace.sm),
                Text(text, style: t.body),
              ],
              if (dictation.message case final message?) ...[
                const SizedBox(height: AxiomSpace.md),
                StatusBanner(message: message, tone: BannerTone.caution),
              ],
              const SizedBox(height: AxiomSpace.lg),
              switch (dictation.phase) {
                DictationPhase.opening ||
                DictationPhase.finishing => const PrimaryAction(
                  label: 'Please wait',
                  onPressed: null,
                  expand: true,
                ),
                DictationPhase.listening => PrimaryAction(
                  label: 'Stop listening',
                  onPressed: dictation.stop,
                  expand: true,
                ),
                DictationPhase.idle => PrimaryAction(
                  label: text.isEmpty ? 'Start dictation' : 'Use this text',
                  onPressed: text.isEmpty
                      ? dictation.start
                      : () => Navigator.of(context).pop(text),
                  expand: true,
                ),
              },
              if (!dictation.active && text.isNotEmpty) ...[
                const SizedBox(height: AxiomSpace.sm),
                SecondaryAction(
                  label: 'Dictate again',
                  onPressed: dictation.start,
                  expand: true,
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
