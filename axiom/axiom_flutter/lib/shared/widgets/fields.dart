// The field uses Cupertino's text gestures; AXIOM supplies the styling.
// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart' show CupertinoTextField;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../app/tokens.dart';
import '../../widgets/interactive.dart';
import 'axiom_icons.dart';

/// A single-line text field.
///
/// Uses the platform text gestures with AXIOM's field styling.
class AxiomTextField extends StatefulWidget {
  const AxiomTextField({
    super.key,
    required this.controller,
    required this.hint,
    this.glyph,
    this.onSubmitted,
    this.onChanged,
    this.semanticLabel,
    this.autofocus = false,
    this.textInputAction = TextInputAction.search,
    this.obscureText = false,
  });

  final TextEditingController controller;
  final String hint;
  final AxiomGlyph? glyph;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;
  final String? semanticLabel;
  final bool autofocus;
  final TextInputAction textInputAction;

  /// Hides what is typed. Used for a key the person pastes in, so it is not
  /// readable over their shoulder or in a screen recording.
  final bool obscureText;

  @override
  State<AxiomTextField> createState() => _AxiomTextFieldState();
}

class _AxiomTextFieldState extends State<AxiomTextField> {
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocusChange);
    widget.controller.addListener(_onTextChange);
  }

  void _onFocusChange() => setState(() {});
  void _onTextChange() => setState(() {});

  @override
  void dispose() {
    _focus.removeListener(_onFocusChange);
    widget.controller.removeListener(_onTextChange);
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    final t = context.ax.text;
    final focused = _focus.hasFocus;
    final empty = widget.controller.text.isEmpty;

    return AnimatedContainer(
      duration: AxiomMotion.feedback,
      curve: AxiomMotion.standard,
      constraints: const BoxConstraints(minHeight: AxiomSpace.touch),
      padding: const EdgeInsets.symmetric(horizontal: AxiomSpace.md),
      decoration: BoxDecoration(
        color: c.surfaceRaised,
        borderRadius: AxiomRadius.card,
        border: Border.all(
          color: focused ? c.accent : c.line,
          width: focused ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          if (widget.glyph != null) ...[
            AxiomIcon(
              widget.glyph!,
              size: 18,
              color: focused ? c.accent : c.inkFaint,
            ),
            const SizedBox(width: AxiomSpace.sm),
          ],
          Expanded(
            child: MergeSemantics(
              child: Semantics(
                label: widget.semanticLabel ?? widget.hint,
                enabled: true,
                child: CupertinoTextField(
                  controller: widget.controller,
                  focusNode: _focus,
                  autofocus: widget.autofocus,
                  decoration: null,
                  padding: const EdgeInsets.symmetric(vertical: AxiomSpace.md),
                  placeholder: widget.hint,
                  placeholderStyle: t.body.copyWith(color: c.inkFaint),
                  style: t.body,
                  cursorColor: c.accent,
                  textInputAction: widget.textInputAction,
                  onSubmitted: widget.onSubmitted,
                  onChanged: widget.onChanged,
                  obscureText: widget.obscureText,
                  autocorrect: !widget.obscureText,
                  enableSuggestions: !widget.obscureText,
                  maxLines: 1,
                ),
              ),
            ),
          ),
          if (!empty)
            IconControlInline(
              glyph: AxiomGlyph.close,
              semanticLabel: 'Clear',
              onPressed: () {
                widget.controller.clear();
                widget.onChanged?.call('');
              },
            ),
        ],
      ),
    );
  }
}

/// A 32 dp control for use inside a field, where 48 dp would not fit.
///
/// The field itself is the 48 dp target; this sits within it, so the smaller
/// size does not cost anyone a reachable tap.
class IconControlInline extends StatelessWidget {
  const IconControlInline({
    super.key,
    required this.glyph,
    required this.semanticLabel,
    this.onPressed,
  });

  final AxiomGlyph glyph;
  final String semanticLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    return AxiomInteractive(
      onTap: onPressed,
      semanticLabel: semanticLabel,
      button: true,
      builder: (context, state) => SizedBox(
        width: 32,
        height: 32,
        child: Center(
          child: AxiomIcon(
            glyph,
            size: 16,
            color: state.lit ? c.ink : c.inkFaint,
          ),
        ),
      ),
    );
  }
}

/// A row of mutually exclusive filters.
class AxiomChoiceChips extends StatelessWidget {
  const AxiomChoiceChips({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelect,
    this.allLabel = 'All',
    this.includeAll = true,
  });

  final List<String> options;

  /// Null means [allLabel].
  final String? selected;

  final ValueChanged<String?> onSelect;
  final String allLabel;
  final bool includeAll;

  @override
  Widget build(BuildContext context) {
    final entries = <(String, String?)>[
      if (includeAll) (allLabel, null),
      for (final option in options) (option, option),
    ];

    return Wrap(
      spacing: AxiomSpace.sm,
      runSpacing: AxiomSpace.sm,
      children: [
        for (final (label, value) in entries)
          _Chip(
            label: label,
            selected: selected == value,
            onPressed: () => onSelect(value),
          ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    final t = context.ax.text;

    return AxiomInteractive(
      onTap: onPressed,
      semanticLabel: label,
      builder: (context, state) => Semantics(
        selected: selected,
        child: AnimatedContainer(
          duration: AxiomMotion.feedback,
          curve: AxiomMotion.standard,
          padding: const EdgeInsets.symmetric(
            horizontal: AxiomSpace.md,
            vertical: AxiomSpace.sm,
          ),
          decoration: BoxDecoration(
            color: selected ? c.ink : null,
            borderRadius: AxiomRadius.pill,
            border: Border.all(
              color: selected
                  ? c.ink
                  : state.lit
                  ? c.accent
                  : c.line,
            ),
          ),
          child: Text(
            label,
            style: t.action.copyWith(color: selected ? c.surface : c.ink),
          ),
        ),
      ),
    );
  }
}

/// A labelled switch, with the explanation beneath rather than hidden.
class AxiomToggleRow extends StatelessWidget {
  const AxiomToggleRow({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.description,
    this.enabled = true,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final String? description;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    final t = context.ax.text;

    return AxiomInteractive(
      onTap: enabled ? () => onChanged(!value) : null,
      semanticLabel: label,
      builder: (context, state) => Semantics(
        toggled: value,
        enabled: enabled,
        child: Container(
          constraints: const BoxConstraints(minHeight: AxiomSpace.touch),
          padding: const EdgeInsets.symmetric(vertical: AxiomSpace.md),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: c.lineSoft)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: t.titleMedium.copyWith(
                        color: enabled ? c.ink : c.inkFaint,
                      ),
                    ),
                    if (description != null) ...[
                      const SizedBox(height: AxiomSpace.xs),
                      Text(description!, style: t.bodySmall),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AxiomSpace.lg),
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: _Switch(
                  value: value,
                  enabled: enabled,
                  lit: state.lit,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Switch extends StatelessWidget {
  const _Switch({
    required this.value,
    required this.enabled,
    required this.lit,
  });

  final bool value;
  final bool enabled;
  final bool lit;

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    final track = !enabled
        ? c.lineSoft
        : value
        ? c.ink
        : c.line;

    return AnimatedContainer(
      duration: AxiomMotion.feedback,
      curve: AxiomMotion.standard,
      width: 44,
      height: 26,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: track,
        borderRadius: AxiomRadius.pill,
        border: Border.all(color: lit && enabled ? c.accent : track, width: 2),
      ),
      child: AnimatedAlign(
        duration: AxiomMotion.feedback,
        curve: AxiomMotion.standard,
        alignment: value ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: value ? c.surface : c.surfaceRaised,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}

/// A heading between blocks of content.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.trailing,
    this.caption,
  });

  final String title;
  final Widget? trailing;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final t = context.ax.text;
    return Padding(
      padding: const EdgeInsets.only(bottom: AxiomSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(title.toUpperCase(), style: t.label),
                ),
              ),
              ?trailing,
            ],
          ),
          if (caption != null) ...[
            const SizedBox(height: AxiomSpace.xs),
            Text(caption!, style: t.bodySmall),
          ],
        ],
      ),
    );
  }
}
