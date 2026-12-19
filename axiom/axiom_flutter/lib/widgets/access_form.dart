import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../core/theme.dart';
import '../services/access_service.dart';
import 'buttons.dart';
import 'layout.dart';

/// The access form. It states plainly where a request goes, enables itself
/// only against a reachable inbox, and never reports a delivery that did not
/// happen.
class AccessForm extends StatefulWidget {
  const AccessForm({super.key, required this.service, required this.focusNode});

  final AccessService service;
  final FocusNode focusNode;

  @override
  State<AccessForm> createState() => AccessFormState();
}

class AccessFormState extends State<AccessForm> {
  final TextEditingController _controller = TextEditingController();

  static const String _defaultNote =
      'Your request is saved with AXIOM. No email is sent.';
  static const String _noEndpoint =
      'Access requests are temporarily unavailable.';

  bool _ready = false;
  bool _submitting = false;
  bool _checked = false;
  bool _invalid = false;
  String _note = 'Connecting to AXIOM…';

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    final status = await widget.service.status();
    if (!mounted) return;
    setState(() {
      _ready = status;
      _note = _ready ? _defaultNote : _noEndpoint;
    });
  }

  Future<void> _submit() async {
    if (_submitting || !_ready) return;
    final value = _controller.text.trim();
    if (!isValidEmail(value)) {
      setState(() {
        _invalid = true;
        _checked = false;
        _note = value.isEmpty
            ? 'A work email is required.'
            : 'Enter a complete email address.';
      });
      widget.focusNode.requestFocus();
      return;
    }
    setState(() {
      _submitting = true;
      _invalid = false;
      _note = 'Saving your request…';
    });
    try {
      await widget.service.request(value);
      if (!mounted) return;
      setState(() {
        _checked = true;
        _note = 'Your request is on file. No email was sent.';
      });
    } on AccessException catch (error) {
      if (!mounted) return;
      setState(() => _note = error.message);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Work email', style: t.accessLabel),
        const SizedBox(height: 2),
        _Field(
          controller: _controller,
          focusNode: widget.focusNode,
          invalid: _invalid,
          onChanged: (_) {
            if (!_invalid && !_checked) return;
            setState(() {
              _invalid = false;
              _checked = false;
              _note = _ready
                  ? _defaultNote
                  : 'Access requests are temporarily unavailable.';
            });
          },
          onSubmitted: (_) => _submit(),
        ),
        const SizedBox(height: 22),
        AxiomButton(
          label: _submitting ? 'Saving…' : 'Request access',
          enabled: _ready && !_submitting,
          busy: _submitting,
          minWidth: 190,
          onPressed: _submit,
        ),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: context.metrics.ch(40, 13),
            minHeight: 3.2 * 13,
          ),
          child: _checked
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Hairline(color: c.ink, width: 220),
                    const SizedBox(height: 18),
                    Semantics(
                      liveRegion: true,
                      child: Text(_note, style: t.accessNoteChecked),
                    ),
                  ],
                )
              : Semantics(
                  liveRegion: true,
                  child: Text(_note, style: t.accessNote),
                ),
        ),
      ],
    );
  }
}

class _Field extends StatefulWidget {
  const _Field({
    required this.controller,
    required this.focusNode,
    required this.invalid,
    required this.onChanged,
    required this.onSubmitted,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool invalid;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;

  @override
  State<_Field> createState() => _FieldState();
}

class _FieldState extends State<_Field> {
  bool _hovered = false;
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(_onFocus);
  }

  void _onFocus() => setState(() => _focused = widget.focusNode.hasFocus);

  @override
  void dispose() {
    widget.focusNode.removeListener(_onFocus);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    final borderColor = _focused
        ? c.accent
        : widget.invalid
        ? c.ink
        : _hovered
        ? c.soft
        : c.line;

    return MouseRegion(
      cursor: SystemMouseCursors.text,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: SizedBox(
        height: 56,
        child: Stack(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: EditableText(
                controller: widget.controller,
                focusNode: widget.focusNode,
                style: t.accessInput,
                cursorColor: c.ink,
                backgroundCursorColor: c.line,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                maxLines: 1,
                inputFormatters: [LengthLimitingTextInputFormatter(254)],
                onChanged: widget.onChanged,
                onSubmitted: widget.onSubmitted,
                selectionColor: c.accent.withValues(alpha: .35),
              ),
            ),
            if (widget.controller.text.isEmpty)
              IgnorePointer(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'you@company.com',
                    style: t.accessInput.copyWith(color: c.muted),
                  ),
                ),
              ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                height: _focused ? 2 : 1,
                color: borderColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
