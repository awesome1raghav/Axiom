import 'package:flutter/widgets.dart';

import 'metrics.dart';
import 'palette.dart';

const String kDisplayFamily = 'Archivo';
const String kUiFamily = 'Inter';

/// CSS distributes half-leading above and below a line; Flutter's default puts
/// it all below. `even` is what keeps the tight display line-heights honest.
const TextHeightBehavior kEvenLeading = TextHeightBehavior(
  applyHeightToFirstAscent: false,
  applyHeightToLastDescent: false,
);

/// The type system. Every size, weight, tracking and line-height is the value
/// from the original stylesheet; em tracking is resolved against its own size.
class AxiomType {
  AxiomType(this.m, this.c);

  final AxiomMetrics m;
  final AxiomPalette c;

  static double _track(double em, double size) => em * size;

  TextStyle _display(
    double size,
    double tracking,
    double lineHeight,
    Color color,
  ) => TextStyle(
    fontFamily: kDisplayFamily,
    fontWeight: FontWeight.w800,
    fontSize: size,
    height: lineHeight,
    letterSpacing: _track(tracking, size),
    color: color,
    leadingDistribution: TextLeadingDistribution.even,
  );

  TextStyle get displayHero => _display(m.heroDisplay, -.05, .88, c.ink);
  TextStyle get displayLg => _display(m.sectionDisplay, -.045, .9, c.ink);
  TextStyle get displayXxl => _display(m.beginDisplay, -.06, .8, c.ink);

  TextStyle get lede => TextStyle(
    fontFamily: kUiFamily,
    fontWeight: FontWeight.w400,
    fontSize: m.lede,
    height: 1.4,
    letterSpacing: _track(-.005, m.lede),
    color: c.ink,
  );

  TextStyle get ledeMuted => lede.copyWith(color: c.muted);

  TextStyle get label => TextStyle(
    fontFamily: kUiFamily,
    fontWeight: FontWeight.w500,
    fontSize: 12,
    height: 1.5,
    letterSpacing: _track(.18, 12),
    color: c.muted,
  );

  TextStyle get labelNum => label.copyWith(color: c.ink);

  TextStyle get micro => TextStyle(
    fontFamily: kUiFamily,
    fontWeight: FontWeight.w500,
    fontSize: 11,
    height: 1.5,
    letterSpacing: _track(.2, 11),
    color: c.muted,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  TextStyle get eyebrow => TextStyle(
    fontFamily: kUiFamily,
    fontWeight: FontWeight.w500,
    fontSize: 12,
    height: 1.5,
    letterSpacing: _track(.24, 12),
    color: c.ink,
  );

  TextStyle brandWord({bool small = false}) {
    final size = small ? 15.0 : 19.0;
    return TextStyle(
      fontFamily: kDisplayFamily,
      fontWeight: FontWeight.w800,
      fontSize: size,
      height: 1,
      letterSpacing: _track(.16, size),
      color: c.ink,
      leadingDistribution: TextLeadingDistribution.even,
    );
  }

  TextStyle navLink(Color color) => TextStyle(
    fontFamily: kUiFamily,
    fontWeight: FontWeight.w500,
    fontSize: 12,
    height: 1,
    letterSpacing: _track(.14, 12),
    color: color,
    leadingDistribution: TextLeadingDistribution.even,
  );

  TextStyle button(Color color, {bool small = false}) {
    final size = small ? (m.narrow ? 12.0 : 13.0) : 14.0;
    return TextStyle(
      fontFamily: kUiFamily,
      fontWeight: FontWeight.w500,
      fontSize: size,
      height: 1,
      letterSpacing: _track(.02, size),
      color: color,
      leadingDistribution: TextLeadingDistribution.even,
    );
  }

  TextStyle get thread => TextStyle(
    fontFamily: kUiFamily,
    fontWeight: FontWeight.w500,
    fontSize: m.narrow ? 13 : 14,
    height: 1,
    color: c.ink,
    leadingDistribution: TextLeadingDistribution.even,
  );

  TextStyle get strataName => TextStyle(
    fontFamily: kDisplayFamily,
    fontWeight: FontWeight.w600,
    fontSize: 15,
    height: 1.3,
    letterSpacing: _track(.02, 15),
    color: c.ink,
  );

  TextStyle get strataNum => TextStyle(
    fontFamily: kUiFamily,
    fontWeight: FontWeight.w500,
    fontSize: 10,
    height: 1.3,
    letterSpacing: _track(.12, 10),
    color: c.muted,
  );

  TextStyle get strataBody => TextStyle(
    fontFamily: kUiFamily,
    fontWeight: FontWeight.w400,
    fontSize: m.narrow ? 13 : 14,
    height: 1.4,
    color: c.muted,
  );

  TextStyle ledgerNum(bool open) => TextStyle(
    fontFamily: kUiFamily,
    fontWeight: FontWeight.w500,
    fontSize: 12,
    height: 1,
    letterSpacing: _track(.14, 12),
    color: open ? c.accent : c.muted,
    fontFeatures: const [FontFeature.tabularFigures()],
    leadingDistribution: TextLeadingDistribution.even,
  );

  TextStyle get ledgerName => TextStyle(
    fontFamily: kDisplayFamily,
    fontWeight: FontWeight.w800,
    fontSize: m.ledgerName,
    height: 1,
    letterSpacing: _track(-.035, m.ledgerName),
    color: c.ink,
    leadingDistribution: TextLeadingDistribution.even,
  );

  TextStyle ledgerHint(bool lit) => TextStyle(
    fontFamily: kUiFamily,
    fontWeight: FontWeight.w400,
    fontSize: m.ledgerHint,
    height: 1.35,
    color: lit ? c.ink : c.muted,
  );

  TextStyle get ledgerBody => TextStyle(
    fontFamily: kUiFamily,
    fontWeight: FontWeight.w400,
    fontSize: 15,
    height: 1.55,
    color: c.muted,
  );

  TextStyle get accessLabel => TextStyle(
    fontFamily: kUiFamily,
    fontWeight: FontWeight.w400,
    fontSize: 12,
    height: 1.5,
    letterSpacing: _track(.04, 12),
    color: c.muted,
  );

  TextStyle get accessInput => TextStyle(
    fontFamily: kUiFamily,
    fontWeight: FontWeight.w400,
    fontSize: 17,
    height: 1.3,
    color: c.ink,
  );

  TextStyle get accessNote => TextStyle(
    fontFamily: kUiFamily,
    fontWeight: FontWeight.w400,
    fontSize: 13,
    height: 1.6,
    color: c.muted,
  );

  TextStyle get accessNoteChecked => TextStyle(
    fontFamily: kDisplayFamily,
    fontWeight: FontWeight.w600,
    fontSize: 15,
    height: 1.5,
    letterSpacing: _track(-.01, 15),
    color: c.ink,
  );

  TextStyle footerLink(Color color) => TextStyle(
    fontFamily: kUiFamily,
    fontWeight: FontWeight.w400,
    fontSize: 12,
    height: 1,
    letterSpacing: _track(.14, 12),
    color: color,
    leadingDistribution: TextLeadingDistribution.even,
  );
}
