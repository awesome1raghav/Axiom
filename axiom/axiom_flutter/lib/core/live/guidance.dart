import 'dart:ui' show Rect;

import 'gs1.dart';

/// How a live mark should read on screen. The tone is a consequence of the
/// data, never of how confident the detector felt.
enum MarkTone {
  /// A date that has already passed.
  alert,

  /// A date close enough to matter.
  caution,

  /// A date read successfully and still comfortably ahead.
  confirmed,

  /// Something was read, but it carries no date to judge.
  neutral,
}

/// One thing the camera is reading right now, and what can honestly be said
/// about it. Everything here is derived from the scanned payload.
class GuidanceMark {
  const GuidanceMark({
    required this.id,
    required this.rawValue,
    required this.symbology,
    required this.headline,
    required this.detail,
    required this.basis,
    required this.tone,
    required this.seenAt,
    this.bounds,
    this.date,
  });

  /// Stable for the same payload, so a label does not flicker or duplicate
  /// while the same code stays in view.
  final String id;
  final String rawValue;
  final String symbology;

  /// Where the code sits in the preview, as a fraction of its width and
  /// height. Null when the detector did not report a position: the label
  /// then has nothing to anchor to and is listed instead.
  final Rect? bounds;

  final String headline;
  final String detail;

  /// Where the headline came from, shown with it so no reading on screen is
  /// left to look like the app recognised the object itself.
  final String basis;

  final MarkTone tone;
  final DateTime seenAt;

  /// The date behind the headline, when the code carried one.
  final DateTime? date;

  GuidanceMark at(Rect? bounds, DateTime seenAt) => GuidanceMark(
    id: id,
    rawValue: rawValue,
    symbology: symbology,
    headline: headline,
    detail: detail,
    basis: basis,
    tone: tone,
    seenAt: seenAt,
    bounds: bounds,
    date: date,
  );
}

/// Turns one decoded code into what the screen should say about it.
///
/// The code is classified before anything is read out of it (see
/// [classifyCode]). A date, and therefore a warning, comes only from a GS1
/// payload whose every field verified. Everything else stays neutral: an
/// unknown date is never presented as fine.
GuidanceMark readMark({
  required String rawValue,
  required CodeFormat format,
  Rect? bounds,
  DateTime? now,
  int cautionWindowDays = 30,
}) {
  final moment = now ?? DateTime.now();
  final today = DateTime(moment.year, moment.month, moment.day);
  final reading = classifyCode(rawValue, format, now: moment);
  final symbology = format.label;

  GuidanceMark neutral(String headline, String detail, String basis) =>
      GuidanceMark(
        id: rawValue,
        rawValue: rawValue,
        symbology: symbology,
        headline: headline,
        detail: detail,
        basis: basis,
        tone: MarkTone.neutral,
        seenAt: moment,
        bounds: bounds,
      );

  switch (reading) {
    case RetailCode(:final checkDigitValid):
      if (checkDigitValid == false) {
        return neutral(
          'Product code did not verify',
          '$symbology $rawValue',
          'The number fails its check digit, so it is probably a misread. '
              'Hold the code steady.',
        );
      }
      return neutral(
        'Product code only',
        '$symbology $rawValue',
        'A retail barcode identifies the product, never its date or batch. '
            'The printed date is the only date on this pack.',
      );

    case Gs1Code(:final data):
      String withLot(String base) {
        final lot = data.lot;
        return lot == null || lot.isEmpty ? base : '$base · Lot $lot';
      }

      final gtin = data.gtin;
      final identity = gtin == null ? symbology : 'GTIN $gtin';

      if (!data.isValid) {
        return neutral(
          'Code could not be verified',
          data.issues.isEmpty ? identity : data.issues.first,
          'Nothing from this code is used, its dates included, until it '
              'reads cleanly.',
        );
      }

      final useBy = data.useByDate;
      if (useBy == null) {
        return neutral(
          'No date in this code',
          withLot(identity),
          'A GS1 code that carries no date field. Read the printed date.',
        );
      }

      final days = useBy.date.difference(today).inDays;
      final (tone, headline) = switch (days) {
        < 0 => (
          MarkTone.alert,
          '${useBy.kind} passed ${_plural(-days, 'day')} ago',
        ),
        0 => (MarkTone.alert, '${useBy.kind} is today'),
        _ when days <= cautionWindowDays => (
          MarkTone.caution,
          '${useBy.kind} in ${_plural(days, 'day')}',
        ),
        _ => (MarkTone.confirmed, '${useBy.kind} ${formatDate(useBy.date)}'),
      };
      return GuidanceMark(
        id: rawValue,
        rawValue: rawValue,
        symbology: symbology,
        headline: headline,
        detail: '${withLot(identity)} · ${formatDate(useBy.date)}',
        basis:
            'Read from the code itself and checked. Nothing was recognised by '
            'sight, and this says nothing else about the item.',
        tone: tone,
        seenAt: moment,
        bounds: bounds,
        date: useBy.date,
      );

    case OtherCode():
      return neutral(
        'Code read',
        '$symbology · ${_shorten(rawValue)}',
        'Nothing in this code says what the object is or when it expires.',
      );
  }
}

String _shorten(String value) =>
    value.length <= 24 ? value : '${value.substring(0, 24)}…';

String _plural(int count, String noun) =>
    count == 1 ? '1 $noun' : '$count ${noun}s';

const List<String> _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String formatDate(DateTime date) =>
    '${date.day} ${_months[date.month - 1]} ${date.year}';
