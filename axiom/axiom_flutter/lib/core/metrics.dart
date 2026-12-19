import 'dart:math' as math;
import 'package:flutter/widgets.dart';

double _clamp(double low, double preferred, double high) =>
    math.min(high, math.max(low, preferred));

/// Every responsive value the original stylesheet expresses with `clamp()` and
/// viewport units, resolved once per layout. Breakpoints match the CSS:
/// 1180 (rail and column shifts), 900 (compact), 560 (narrow).
@immutable
class AxiomMetrics {
  AxiomMetrics(this.size, {required this.liveSculpture})
    : compact = size.width <= 900,
      narrow = size.width <= 560,
      mid = size.width <= 1180,
      shortDesktop = size.height <= 760 && size.width > 900;

  final Size size;
  final bool liveSculpture;
  final bool compact;
  final bool narrow;
  final bool mid;
  final bool shortDesktop;

  double get w => size.width;
  double get h => size.height;

  double vw(double percent) => w * percent / 100;
  double vh(double percent) => h * percent / 100;

  /// --pad: clamp(20px, 4.4vw, 76px); --max: 1680px
  double get pad => _clamp(20, vw(4.4), 76);
  static const double maxWidth = 1680;

  /// --header: 76px, 64px at or below 900.
  double get header => compact ? 64 : 76;

  /// Horizontal inset of the centred content column, in viewport coordinates.
  double get gutter => math.max(pad, (w - math.min(maxWidth, w)) / 2 + pad);
  double get contentWidth => math.min(maxWidth, w) - pad * 2;

  // ---- display sizes ----------------------------------------------------

  double get heroDisplay {
    if (narrow) return _clamp(48, vw(15.4), 73.6);
    if (shortDesktop) return _clamp(51.2, math.min(vw(7.3), vh(12.5)), 144);
    return _clamp(54.4, vw(7.3), 152);
  }

  double get sectionDisplay {
    if (narrow) return _clamp(41.6, vw(13), 57.6);
    if (compact) return _clamp(44, vw(6.4), 108);
    return _clamp(44, vw(5.9), 104);
  }

  double get beginDisplay {
    if (narrow) return _clamp(83.2, vw(31), 144);
    if (compact) return _clamp(80, vw(15), 280);
    return _clamp(96, vw(12), 176);
  }

  double get lede => _clamp(17, vw(1.35), 21);

  double get ledgerName {
    if (compact) return _clamp(20, vw(3.5), 30);
    return _clamp(28, vw(2.6), 42);
  }

  double get ledgerHint => narrow ? 13 : (compact ? 14 : 12);

  // ---- spacing ----------------------------------------------------------

  double get heroColumnGap => _clamp(24, vw(3), 56);
  double get heroContentGap => compact ? 18 : _clamp(22, vh(3.4), 36);
  double get heroMetaTop =>
      compact ? 0 : (shortDesktop ? 22 : _clamp(28, vh(4.6), 52));
  double get heroMetaGap => compact ? 22 : _clamp(24, vw(3.2), 56);
  double get threadsTop =>
      compact ? 26 : (shortDesktop ? 24 : _clamp(32, vh(6), 72));
  double get heroFootTop => _clamp(18, vh(3), 32);
  double get heroPadTop => compact ? header + 20 : header + 32;
  double get heroPadBottom => _clamp(20, vh(3.4), 36);

  double get beginPadBottom => compact ? _clamp(48, vh(9), 96) : 64;
  double get beginRowGap => _clamp(32, vw(5), 96);

  /// The compact gallery band: a fixed lane below the header through which the
  /// page scrolls, so the object is never crowded out by full-width text.
  double get galleryHeight => _clamp(190, vh(32), 300);
  double get shelf => compact && liveSculpture ? 76 + galleryHeight + 16 : 0;

  /// 1ch, measured on Inter's tabular zero.
  double ch(double count, double fontSize) => count * fontSize * .55;

  @override
  bool operator ==(Object other) =>
      other is AxiomMetrics &&
      other.size == size &&
      other.liveSculpture == liveSculpture;

  @override
  int get hashCode => Object.hash(size, liveSculpture);
}
