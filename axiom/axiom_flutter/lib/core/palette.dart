import 'package:flutter/painting.dart';

/// The achromatic system, carried over unchanged from the original stylesheet.
/// Roughly 80% neutral, 15% tonal contrast, 5% signal blue; the accent marks
/// state — what is live, selected or focused — and is never decoration.
class AxiomPalette {
  const AxiomPalette({
    required this.paper,
    required this.ink,
    required this.muted,
    required this.soft,
    required this.accent,
    required this.line,
    required this.lineSoft,
    required this.ruleWarm,
    required this.isDark,
  });

  final Color paper;
  final Color ink;
  final Color muted;
  final Color soft;
  final Color accent;
  final Color line;
  final Color lineSoft;
  final Color ruleWarm;
  final bool isDark;

  // Fixed material references, identical in both themes.
  static const Color ivory = Color(0xFFF2F0EB);
  static const Color stone = Color(0xFFD8D5CE);
  static const Color titanium = Color(0xFFAAB2BC);
  static const Color graphite = Color(0xFF292D32);
  static const Color obsidian = Color(0xFF101216);
  static const Color signal = Color(0xFF315D87);

  static const AxiomPalette light = AxiomPalette(
    paper: ivory,
    ink: obsidian,
    muted: Color(0xFF5B5E63),
    soft: Color(0xFF74767B),
    accent: signal,
    line: Color(0x29101216), // rgba(16,18,22,.16)
    lineSoft: Color(0x13101216), // rgba(16,18,22,.075)
    ruleWarm: Color(0x1A292D32), // rgba(41,45,50,.1)
    isDark: false,
  );

  static const AxiomPalette dark = AxiomPalette(
    paper: Color(0xFF0B0D10),
    ink: ivory,
    muted: Color(0xFF9FA4AA),
    soft: Color(0xFF868A90),
    accent: Color(0xFF7FA8D2),
    line: Color(0x33F2F0EB), // rgba(242,240,235,.2)
    lineSoft: Color(0x17F2F0EB), // rgba(242,240,235,.09)
    ruleWarm: Color(0x1FF2F0EB), // rgba(242,240,235,.12)
    isDark: true,
  );

  /// The page crosses to obsidian once, on the way into Contact. Interpolating
  /// the whole palette keeps that a deliberate dip rather than a hard cut.
  static AxiomPalette lerp(double t) {
    if (t <= 0) return light;
    if (t >= 1) return dark;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return AxiomPalette(
      paper: c(light.paper, dark.paper),
      ink: c(light.ink, dark.ink),
      muted: c(light.muted, dark.muted),
      soft: c(light.soft, dark.soft),
      accent: c(light.accent, dark.accent),
      line: c(light.line, dark.line),
      lineSoft: c(light.lineSoft, dark.lineSoft),
      ruleWarm: c(light.ruleWarm, dark.ruleWarm),
      isDark: t > .5,
    );
  }
}
