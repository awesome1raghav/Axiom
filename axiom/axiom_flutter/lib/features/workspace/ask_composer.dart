import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../app/tokens.dart';
import '../../core/domain/domain.dart';
import '../../shared/widgets/axiom_icons.dart';
import '../../shared/widgets/fields.dart';
import '../../widgets/interactive.dart';

/// The question bar, reachable from every view.
///
/// The microphone is shown in the state it is actually in. Tapping it when
/// no adapter exists explains that and leaves typing available; it never
/// animates as though something were listening.
class AskComposer extends StatelessWidget {
  const AskComposer({
    super.key,
    required this.controller,
    required this.onSend,
    required this.voiceState,
    required this.onVoice,
    required this.busy,
    this.onCancel,
    this.contextLabel,
  });

  final TextEditingController controller;
  final ValueChanged<String> onSend;
  final CapabilityState voiceState;
  final VoidCallback onVoice;
  final bool busy;
  final VoidCallback? onCancel;

  /// The part the question will be attached to, when one is selected.
  final String? contextLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    final t = context.ax.text;

    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.line)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AxiomSpace.readableInset(
              MediaQuery.sizeOf(context).width,
            ),
            vertical: AxiomSpace.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (contextLabel != null) ...[
                Text('ABOUT ${contextLabel!.toUpperCase()}', style: t.label),
                const SizedBox(height: AxiomSpace.sm),
              ],
              if (busy) ...[
                Row(
                  children: [
                    Expanded(
                      child: Semantics(
                        liveRegion: true,
                        child: Text('Working on your question', style: t.label),
                      ),
                    ),
                    if (onCancel != null)
                      GestureDetector(
                        onTap: onCancel,
                        child: Text(
                          'CANCEL',
                          style: t.label.copyWith(color: c.accent),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AxiomSpace.sm),
              ],
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: AxiomTextField(
                      controller: controller,
                      hint: 'Ask about this object',
                      semanticLabel: 'Ask a question about this object',
                      textInputAction: TextInputAction.send,
                      onSubmitted: (value) {
                        if (value.trim().isEmpty) return;
                        onSend(value.trim());
                      },
                    ),
                  ),
                  const SizedBox(width: AxiomSpace.sm),
                  _VoiceButton(state: voiceState, onPressed: onVoice),
                  const SizedBox(width: AxiomSpace.sm),
                  _SendButton(
                    onPressed: busy
                        ? null
                        : () {
                            final text = controller.text.trim();
                            if (text.isEmpty) return;
                            onSend(text);
                          },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VoiceButton extends StatelessWidget {
  const _VoiceButton({required this.state, required this.onPressed});

  final CapabilityState state;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    final usable = state.isUsable || state == CapabilityState.needsPermission;

    return AxiomInteractive(
      onTap: onPressed,
      semanticLabel: usable ? 'Ask by voice' : 'Voice input, ${state.label}',
      button: true,
      builder: (context, interaction) => Container(
        width: AxiomSpace.touch,
        height: AxiomSpace.touch,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: interaction.focused ? c.accent : c.line,
            width: interaction.focused ? 2 : 1,
          ),
        ),
        child: AxiomIcon(
          AxiomGlyph.voice,
          size: 19,
          color: usable ? c.ink : c.inkFaint,
        ),
      ),
    );
  }
}

class _SendButton extends StatelessWidget {
  const _SendButton({this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    final enabled = onPressed != null;

    return AxiomInteractive(
      onTap: onPressed,
      semanticLabel: 'Send the question',
      button: true,
      builder: (context, interaction) => AnimatedContainer(
        duration: AxiomMotion.feedback,
        curve: AxiomMotion.standard,
        width: AxiomSpace.touch,
        height: AxiomSpace.touch,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: enabled
              ? (interaction.pressed ? c.accent : c.ink)
              : c.lineSoft,
          shape: BoxShape.circle,
        ),
        child: AxiomIcon(
          AxiomGlyph.forward,
          size: 19,
          color: enabled ? c.surface : c.inkFaint,
        ),
      ),
    );
  }
}
