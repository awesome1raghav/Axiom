import 'package:flutter/widgets.dart';

import '../core/palette.dart';

export '../core/palette.dart';

/// Semantic colour, spacing, radius, motion and type for the phone app.
///
/// The landing page keeps its own [AxiomTheme] in `core/`; this is the handheld
/// instrument's system. Both read the same brand constants from [AxiomPalette],
/// so the two surfaces cannot drift apart.
@immutable
class AxiomTokens {
  const AxiomTokens({required this.colors, required this.text});

  final AxiomColors colors;
  final AxiomTextStyles text;

  static const AxiomTokens light = AxiomTokens(
    colors: AxiomColors.light,
    text: AxiomTextStyles.light,
  );

  static const AxiomTokens dark = AxiomTokens(
    colors: AxiomColors.dark,
    text: AxiomTextStyles.dark,
  );
}

/// Spacing follows a 4/8 rhythm; screens use [gutter] for their outer padding.
abstract final class AxiomSpace {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double huge = 48;

  /// Outer page padding. 16–24 dp per the spec, by width.
  static double gutter(double width) => width < 380 ? lg : 20;

  /// The smallest comfortable touch target.
  static const double touch = 48;

  /// Keeps a column of text and controls readable on a wide screen by
  /// holding it to [maxWidth] and centring what is left over.
  static double readableInset(double width, {double maxWidth = 680}) {
    final gutterWidth = gutter(width);
    if (width <= maxWidth + gutterWidth * 2) return gutterWidth;
    return (width - maxWidth) / 2;
  }
}

abstract final class AxiomRadius {
  static const Radius sm = Radius.circular(8);
  static const Radius md = Radius.circular(14);
  static const Radius lg = Radius.circular(22);
  static const BorderRadius card = BorderRadius.all(md);
  static const BorderRadius sheet = BorderRadius.vertical(top: lg);
  static const BorderRadius pill = BorderRadius.all(Radius.circular(999));
}

/// Interruptible by design: state feedback is short, routes a little longer.
abstract final class AxiomMotion {
  static const Duration feedback = Duration(milliseconds: 160);
  static const Duration state = Duration(milliseconds: 220);
  static const Duration route = Duration(milliseconds: 280);
  static const Curve standard = Curves.easeOutCubic;
}

/// Every colour the app is allowed to paint with.
@immutable
class AxiomColors {
  const AxiomColors({
    required this.surface,
    required this.surfaceRaised,
    required this.surfaceSunken,
    required this.ink,
    required this.inkMuted,
    required this.inkFaint,
    required this.accent,
    required this.accentSurface,
    required this.line,
    required this.lineSoft,
    required this.success,
    required this.caution,
    required this.danger,
    required this.onAccent,
    required this.isDark,
  });

  /// Page background.
  final Color surface;

  /// Cards, sheets and bars sitting on [surface].
  final Color surfaceRaised;

  /// Immersive camera and viewer surfaces.
  final Color surfaceSunken;

  final Color ink;
  final Color inkMuted;
  final Color inkFaint;

  /// Selected, active, focused, actionable. Never decoration.
  final Color accent;

  /// A wash of [accent] for selected rows and badges.
  final Color accentSurface;

  final Color line;
  final Color lineSoft;

  /// Semantic feedback. Always paired with a label or icon, never colour alone.
  final Color success;
  final Color caution;
  final Color danger;

  final Color onAccent;
  final bool isDark;

  static const AxiomColors light = AxiomColors(
    surface: AxiomPalette.ivory,
    surfaceRaised: Color(0xFFFBFAF7),
    surfaceSunken: AxiomPalette.obsidian,
    ink: AxiomPalette.obsidian,
    inkMuted: Color(0xFF5B5E63),
    inkFaint: Color(0xFF8B8E93),
    accent: AxiomPalette.signal,
    accentSurface: Color(0x14315D87),
    line: Color(0x29101216),
    lineSoft: Color(0x14101216),
    success: Color(0xFF2E6B4F),
    caution: Color(0xFF8A5A1C),
    danger: Color(0xFF8E3B33),
    onAccent: AxiomPalette.ivory,
    isDark: false,
  );

  /// The instrument at night: obsidian surfaces that match the landing
  /// page's sculpture, ivory ink, and the signal blue lifted for contrast.
  static const AxiomColors dark = AxiomColors(
    surface: Color(0xFF0C0E11),
    surfaceRaised: Color(0xFF171A1F),
    surfaceSunken: Color(0xFF07080A),
    ink: AxiomPalette.ivory,
    inkMuted: Color(0xFFA7AEB6),
    inkFaint: Color(0xFF80868D),
    accent: Color(0xFF8FB8E6),
    accentSurface: Color(0x268FB8E6),
    line: Color(0x2EF2F0EB),
    lineSoft: Color(0x14F2F0EB),
    success: Color(0xFF7FC2A1),
    caution: Color(0xFFD9A860),
    danger: Color(0xFFE08C83),
    onAccent: Color(0xFF07080A),
    isDark: true,
  );
}

/// A compact hierarchy sized for a phone, not a landing page.
@immutable
class AxiomTextStyles {
  const AxiomTextStyles._(this._ink, this._muted);

  final Color _ink;
  final Color _muted;

  static const AxiomTextStyles light = AxiomTextStyles._(
    AxiomPalette.obsidian,
    Color(0xFF5B5E63),
  );
  static const AxiomTextStyles dark = AxiomTextStyles._(
    AxiomPalette.ivory,
    Color(0xFFA3AAB2),
  );

  static const String display = 'Archivo';
  static const String ui = 'Inter';

  TextStyle get displayLarge => TextStyle(
    fontFamily: display,
    fontSize: 31,
    height: 1.12,
    fontWeight: FontWeight.w800,
    letterSpacing: -.7,
    color: _ink,
  );

  TextStyle get displayMedium => TextStyle(
    fontFamily: display,
    fontSize: 25,
    height: 1.16,
    fontWeight: FontWeight.w800,
    letterSpacing: -.5,
    color: _ink,
  );

  TextStyle get titleLarge => TextStyle(
    fontFamily: display,
    fontSize: 19,
    height: 1.25,
    fontWeight: FontWeight.w600,
    letterSpacing: -.2,
    color: _ink,
  );

  TextStyle get titleMedium => TextStyle(
    fontFamily: ui,
    fontSize: 16,
    height: 1.3,
    fontWeight: FontWeight.w500,
    color: _ink,
  );

  TextStyle get body => TextStyle(
    fontFamily: ui,
    fontSize: 15,
    height: 1.47,
    fontWeight: FontWeight.w400,
    color: _ink,
  );

  TextStyle get bodyMuted => body.copyWith(color: _muted);

  TextStyle get bodySmall => TextStyle(
    fontFamily: ui,
    fontSize: 13,
    height: 1.45,
    fontWeight: FontWeight.w400,
    color: _muted,
  );

  TextStyle get action => TextStyle(
    fontFamily: ui,
    fontSize: 15,
    height: 1.2,
    fontWeight: FontWeight.w500,
    color: _ink,
  );

  /// Small caps used for eyebrows, badges and nav labels.
  TextStyle get label => TextStyle(
    fontFamily: ui,
    fontSize: 11,
    height: 1.3,
    fontWeight: FontWeight.w500,
    letterSpacing: .9,
    color: _muted,
  );

  /// Stable identifiers — component IDs, revisions — read as data, not prose.
  TextStyle get mono => TextStyle(
    fontFamily: ui,
    fontSize: 12,
    height: 1.35,
    fontWeight: FontWeight.w500,
    letterSpacing: .2,
    color: _muted,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}

/// Puts [AxiomTokens] in the tree. Read it with `context.ax`.
class AxiomAppTheme extends InheritedWidget {
  const AxiomAppTheme({super.key, required this.tokens, required super.child});

  final AxiomTokens tokens;

  static AxiomTokens of(BuildContext context) {
    final found = context.dependOnInheritedWidgetOfExactType<AxiomAppTheme>();
    assert(found != null, 'No AxiomAppTheme above this widget.');
    return found!.tokens;
  }

  @override
  bool updateShouldNotify(AxiomAppTheme old) => old.tokens != tokens;
}

extension AxiomTokenAccess on BuildContext {
  AxiomTokens get ax => AxiomAppTheme.of(this);
}
